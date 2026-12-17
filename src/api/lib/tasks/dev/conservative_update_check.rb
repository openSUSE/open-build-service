require 'bundler'
require 'open3'
require 'tmpdir'

# Verifies that a Depfu update branch is what a conservative update of the same gem would produce.
#
# It resolves the base lockfile again with `bundle lock --update <gem> --conservative` in a temporary
# directory and compares the result with the lockfile of the Depfu branch. This class only depends on
# Bundler and git, so it can run without loading Rails.
class ConservativeUpdateCheck # rubocop:disable Metrics/ClassLength
  class Error < StandardError; end

  BRANCH_PATTERN = %r{\Adepfu/update/srcapi(?:-[\w.]+)?/(?<gem>.+)-(?<version>\d[\w.]*)\z}
  GEMFILE = 'src/api/Gemfile'.freeze
  LOCKFILE = 'src/api/Gemfile.lock'.freeze
  GEM_CACHE = 'src/api/vendor/cache'.freeze
  DEFAULT_REPO_DIR = File.expand_path('../../../../..', __dir__)

  Result = Struct.new(:status, :gem_name, :target_version, :differences, :conservative_lockfile, keyword_init: true) do
    def exit_code
      status == :mismatch ? 1 : 0
    end
  end

  def self.parse_branch(branch)
    match = BRANCH_PATTERN.match(branch.to_s)
    raise Error, "'#{branch}' is not a Depfu branch name (depfu/update/srcapi/<gem>-<version>)" unless match

    [match[:gem], match[:version]]
  end

  def self.specs(lockfile_content)
    Bundler::LockfileParser.new(lockfile_content).specs.to_h do |spec|
      platform = spec.platform.to_s == 'ruby' ? '' : " (#{spec.platform})"
      ["#{spec.name}#{platform}", spec.version.to_s]
    end
  end

  def initialize(depfu_ref:, base_ref: 'origin/master', branch: nil, repo_dir: DEFAULT_REPO_DIR)
    @repo_dir = repo_dir
    @depfu_ref = resolve_ref(depfu_ref)
    @branch = branch || depfu_ref
    @base = git('merge-base', @depfu_ref, resolve_ref(base_ref)).strip
  end

  def run
    gem_name, target_version = self.class.parse_branch(@branch)
    base_lock = self.class.specs(git('show', "#{@base}:#{LOCKFILE}"))
    depfu_lock = self.class.specs(git('show', "#{@depfu_ref}:#{LOCKFILE}"))
    conservative_lockfile = conservative_lockfile(gem_name)
    conservative_lock = self.class.specs(conservative_lockfile)

    differences = (depfu_lock.keys | conservative_lock.keys).sort.filter_map do |name|
      next if depfu_lock[name] == conservative_lock[name]

      { name: name, base: base_lock[name], depfu: depfu_lock[name], conservative: conservative_lock[name] }
    end

    Result.new(status: status_for(differences, gem_name, target_version), gem_name: gem_name,
               target_version: target_version, differences: differences, conservative_lockfile: conservative_lockfile)
  end

  # Returns the exit code. On a difference, offers (or, with apply: true, just does) replacing the Depfu
  # lockfile and cached gems with the conservative ones.
  def resolve(result, apply: false, input: $stdin, output: $stdout)
    return result.exit_code if result.status == :match

    plan = apply_plan(result)
    if apply || (input.tty? && confirm?(plan, input, output))
      output.puts describe_plan(plan) if apply
      output.puts apply!(plan)
      return 0
    end

    warn 'Re-run with --apply to use the conservative result.' unless input.tty?
    result.exit_code
  end

  def apply_plan(result)
    plan = { switch_to: nil, from: nil, remove: [], restore: [], fetch: [], lockfile: result.conservative_lockfile }
    plan[:to] = @branch.delete_prefix('origin/')
    plan[:gem] = result.gem_name
    current = git('rev-parse', '--abbrev-ref', 'HEAD').strip
    plan[:switch_to] = plan[:to] unless current == plan[:to]
    plan[:from] = current

    result.differences.each do |difference|
      plan[:remove] << gem_file(difference[:name], difference[:depfu]) if difference[:depfu]
      next unless difference[:conservative]

      file = gem_file(difference[:name], difference[:conservative])
      if tracked?(@depfu_ref, file)
        next
      elsif tracked?(@base, file)
        plan[:restore] << file
      else
        plan[:fetch] << { file: file, name: difference[:name].sub(/ \(.*\)\z/, ''), version: difference[:conservative] }
      end
    end
    plan
  end

  def describe_plan(plan)
    lines = ['This will:']
    lines << "  * switch from `#{plan[:from]}` to `#{plan[:switch_to]}` (git switch)" if plan[:switch_to]
    lines << "  * overwrite #{LOCKFILE}"
    plan[:remove].each { |file| lines << "  * remove #{file}" }
    plan[:restore].each { |file| lines << "  * restore #{file} from the base branch" }
    plan[:fetch].each { |gem| lines << "  * download #{gem[:file]} from rubygems.org" }
    lines.join("\n")
  end

  def apply!(plan)
    messages = []
    ensure_clean_tree
    messages << switch_branch(plan) if plan[:switch_to]
    File.write(File.join(@repo_dir, LOCKFILE), plan[:lockfile])
    plan[:remove].each { |file| git('rm', '-q', '-f', '--ignore-unmatch', '--', file) }
    plan[:restore].each { |file| File.binwrite(File.join(@repo_dir, file), git_binary('show', "#{@base}:#{file}")) }
    plan[:fetch].each { |gem| fetch_gem(gem) }
    git('add', '-A', '--', LOCKFILE, GEM_CACHE)
    messages << ['Staged the conservative update. Review and publish it from the host:', '  git diff --staged',
                 "  git commit -m 'Use conservative update for #{plan[:gem]}'", '  git push origin HEAD'].join("\n")
    messages.join("\n")
  end

  def report(result)
    case result.status
    when :match
      "✅ The Depfu update of `#{result.gem_name}` to #{result.target_version} matches a conservative update."
    when :outdated
      difference = result.differences.first
      "ℹ️ `#{result.gem_name}` #{result.target_version} was proposed by Depfu, but a conservative update now " \
        "resolves to #{difference[:conservative]}. The Depfu PR is probably out of date."
    else
      mismatch_report(result)
    end
  end

  private

  def confirm?(plan, input, output)
    output.puts describe_plan(plan)
    output.print 'Apply the conservative result? [y/N] '
    input.gets.to_s.strip.casecmp?('y')
  end

  def gem_file(key, version)
    name, platform = key.match(/\A(.+?)(?: \((.+)\))?\z/).captures
    "#{GEM_CACHE}/#{[name, version, platform].compact.join('-')}.gem"
  end

  def tracked?(ref, file)
    _output, _error, status = Open3.capture3(*git_command('cat-file', '-e', "#{ref}:#{file}"))
    status.success?
  end

  def ensure_clean_tree
    return if git('status', '--porcelain', '--', LOCKFILE, GEM_CACHE).empty?

    raise Error, "#{LOCKFILE} or #{GEM_CACHE} has local changes. Commit or stash them first."
  end

  def switch_branch(plan)
    target = plan[:switch_to]
    exists = Open3.capture3(*git_command('rev-parse', '--verify', '--quiet', "refs/heads/#{target}")).last.success?
    exists ? git('switch', '--quiet', target) : git('switch', '--quiet', '-c', target, '--track', "origin/#{target}")
    raise Error, "`#{target}` is not at the commit that was checked (#{@depfu_ref})." unless git('rev-parse', 'HEAD').strip == @depfu_ref

    "Switched from `#{plan[:from]}` to `#{target}`."
  end

  def fetch_gem(gem)
    Bundler.with_unbundled_env do
      output, status = Open3.capture2e('gem', 'fetch', gem[:name], '-v', gem[:version], '--platform', 'ruby',
                                       chdir: File.join(@repo_dir, GEM_CACHE))
      raise Error, "gem fetch #{gem[:name]} #{gem[:version]} failed:\n#{output}" unless status.success?
    end
  end

  def mismatch_report(result)
    lines = ["⚠️ The Depfu update of `#{result.gem_name}` differs from a conservative update.", '',
             '| Gem | Base | Depfu | Conservative |', '| --- | --- | --- | --- |']
    result.differences.each do |difference|
      lines << "| #{difference[:name]} | #{difference[:base] || '-'} | #{difference[:depfu] || '-'} | " \
               "#{difference[:conservative] || '-'} |"
    end
    lines.join("\n")
  end

  def status_for(differences, gem_name, target_version)
    return :match if differences.empty?

    only_target = differences.length == 1 && differences.first[:name] == gem_name
    return :mismatch unless only_target

    newer = Gem::Version.new(differences.first[:conservative].to_s) > Gem::Version.new(target_version) if differences.first[:conservative]
    newer ? :outdated : :mismatch
  end

  def conservative_lockfile(gem_name)
    Dir.mktmpdir('conservative_update_check') do |dir|
      File.write(File.join(dir, 'Gemfile'), git('show', "#{@depfu_ref}:#{GEMFILE}"))
      File.write(File.join(dir, 'Gemfile.lock'), git('show', "#{@base}:#{LOCKFILE}"))

      Bundler.with_unbundled_env do
        output, status = Open3.capture2e({ 'BUNDLE_GEMFILE' => File.join(dir, 'Gemfile') },
                                         'bundle', 'lock', '--update', gem_name, '--conservative', chdir: dir)
        raise Error, "bundle lock failed:\n#{output}" unless status.success?
      end

      File.read(File.join(dir, 'Gemfile.lock'))
    end
  end

  def resolve_ref(ref)
    [ref, "origin/#{ref}"].each do |candidate|
      output, _error, status = Open3.capture3(*git_command('rev-parse', '--verify', '--quiet', "#{candidate}^{commit}"))
      return output.strip if status.success?
    end
    raise Error, "Could not find git ref '#{ref}'"
  end

  # safe.directory lets git work on a mounted repository owned by another user (e.g. in the frontend container)
  def git_command(*args)
    ['git', '-c', "safe.directory=#{@repo_dir}", '-C', @repo_dir, *args]
  end

  def git_binary(*args)
    output, error, status = Open3.capture3(*git_command(*args), binmode: true)
    raise Error, "git #{args.join(' ')} failed: #{error}" unless status.success?

    output
  end

  def git(*args)
    output, error, status = Open3.capture3(*git_command(*args))
    raise Error, "git #{args.join(' ')} failed: #{error}" unless status.success?

    output
  end
end
