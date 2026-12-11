require_relative '../../lib/tasks/dev/conservative_update_check'

RSpec.describe ConservativeUpdateCheck do
  let(:repo_dir) { Dir.mktmpdir }
  let(:gemfile) { "source 'https://rubygems.org'\n" }
  let(:gem_cache) { File.join(repo_dir, 'src/api/vendor/cache') }
  let(:check) { described_class.new(depfu_ref: 'depfu/update/srcapi/sanitize-7.0.3', base_ref: 'master', repo_dir: repo_dir) }

  def lockfile(specs)
    lines = specs.map { |name, version| "    #{name} (#{version})" }
    "GEM\n  remote: https://rubygems.org/\n  specs:\n#{lines.join("\n")}\n\nPLATFORMS\n  ruby\n\nDEPENDENCIES\n\nBUNDLED WITH\n   4.0.20\n"
  end

  def git(*args)
    system('git', '-C', repo_dir, '-c', 'user.name=t', '-c', 'user.email=t@example.com', *args, out: File::NULL, err: File::NULL) || raise("git #{args} failed")
  end

  def commit_lockfile(specs, gems: [], removed_gems: [])
    FileUtils.mkdir_p([File.join(repo_dir, 'src/api'), gem_cache])
    File.write(File.join(repo_dir, 'src/api/Gemfile'), gemfile)
    File.write(File.join(repo_dir, 'src/api/Gemfile.lock'), lockfile(specs))
    removed_gems.each { |file| FileUtils.rm_f(File.join(gem_cache, file)) }
    gems.each { |file| File.write(File.join(gem_cache, file), file) }
    git('add', '-A')
    git('commit', '-m', 'update')
  end

  def git_output(*args)
    `git -C #{repo_dir} #{args.join(' ')}`.strip
  end

  before do
    git('init', '-b', 'master')
    commit_lockfile({ 'crass' => '1.0.8', 'sanitize' => '7.0.2' }, gems: ['crass-1.0.8.gem', 'sanitize-7.0.2.gem'])
    git('checkout', '-b', 'depfu/update/srcapi/sanitize-7.0.3')
    commit_lockfile({ 'crass' => '1.0.9', 'sanitize' => '7.0.3' }, gems: ['crass-1.0.9.gem', 'sanitize-7.0.3.gem'],
                                                                   removed_gems: ['crass-1.0.8.gem', 'sanitize-7.0.2.gem'])
    git('checkout', 'master')
    allow(check).to receive(:conservative_lockfile).and_return(lockfile(conservative))
  end

  after { FileUtils.remove_entry(repo_dir) }

  describe '.parse_branch' do
    let(:conservative) { {} }

    it 'extracts gem and version' do
      expect(described_class.parse_branch('depfu/update/srcapi/sanitize-7.0.3')).to eq(['sanitize', '7.0.3'])
    end

    it 'supports hyphenated gem names' do
      expect(described_class.parse_branch('depfu/update/srcapi/rails-html-sanitizer-1.6.0')).to eq(['rails-html-sanitizer', '1.6.0'])
    end

    it 'supports maintenance branches' do
      expect(described_class.parse_branch('depfu/update/srcapi-2.10/rack-2.2.26')).to eq(['rack', '2.2.26'])
    end

    it 'rejects other branches' do
      expect { described_class.parse_branch('master') }.to raise_error(described_class::Error)
    end
  end

  describe '.specs' do
    let(:conservative) { {} }

    it 'maps gem names to versions' do
      expect(described_class.specs(lockfile('crass' => '1.0.9', 'sanitize' => '7.0.3'))).to eq('crass' => '1.0.9', 'sanitize' => '7.0.3')
    end
  end

  describe '#run' do
    context 'when the conservative update gives the same result' do
      let(:conservative) { { 'crass' => '1.0.9', 'sanitize' => '7.0.3' } }

      it 'matches' do
        expect(check.run).to have_attributes(status: :match, exit_code: 0)
      end
    end

    context 'when the conservative update keeps indirect dependencies' do
      let(:conservative) { { 'crass' => '1.0.8', 'sanitize' => '7.0.3' } }

      it 'reports the mismatch' do
        expect(check.run).to have_attributes(status: :mismatch, exit_code: 1)
      end

      it 'lists the differing gems' do
        expect(check.report(check.run)).to include('| crass | 1.0.8 | 1.0.9 | 1.0.8 |')
      end
    end

    context 'when a newer version of the gem is available' do
      let(:conservative) { { 'crass' => '1.0.9', 'sanitize' => '7.0.4' } }

      it 'reports the PR as outdated' do
        expect(check.run.status).to eq(:outdated)
      end
    end
  end

  describe '#apply_plan' do
    context 'when the conservative version is in the base branch' do
      let(:conservative) { { 'crass' => '1.0.8', 'sanitize' => '7.0.3' } }

      it 'restores the base gem file and removes the depfu one' do
        expect(check.apply_plan(check.run)).to include(switch_to: 'depfu/update/srcapi/sanitize-7.0.3', remove: ['src/api/vendor/cache/crass-1.0.9.gem'],
                                                       restore: ['src/api/vendor/cache/crass-1.0.8.gem'], fetch: [])
      end
    end

    context 'when the conservative version is in neither branch' do
      let(:conservative) { { 'crass' => '1.0.9', 'sanitize' => '7.0.4' } }

      it 'downloads the gem file' do
        expect(check.apply_plan(check.run)[:fetch]).to eq([{ file: 'src/api/vendor/cache/sanitize-7.0.4.gem', name: 'sanitize', version: '7.0.4' }])
      end
    end

    context 'when the depfu branch is already checked out' do
      let(:conservative) { { 'crass' => '1.0.8', 'sanitize' => '7.0.3' } }

      it 'does not switch branch' do
        git('checkout', 'depfu/update/srcapi/sanitize-7.0.3')
        expect(check.apply_plan(check.run)[:switch_to]).to be_nil
      end
    end
  end

  describe '#resolve' do
    let(:conservative) { { 'crass' => '1.0.8', 'sanitize' => '7.0.3' } }
    let(:input) { instance_double(IO, tty?: true) }
    let(:stdout) { StringIO.new }

    it 'applies the conservative result after confirmation' do
      allow(input).to receive(:gets).and_return("y\n")
      expect(check.resolve(check.run, input: input, output: stdout)).to eq(0)
      expect(stdout.string).to include('switch from `master` to `depfu/update/srcapi/sanitize-7.0.3`')
    end

    it 'stages the conservative lockfile and gem files on the depfu branch' do
      check.resolve(check.run, apply: true, input: input, output: stdout)
      expect(git_output('rev-parse', '--abbrev-ref', 'HEAD')).to eq('depfu/update/srcapi/sanitize-7.0.3')
      expect(git_output('diff', '--staged', '--name-status')).to include("M\tsrc/api/Gemfile.lock", "A\tsrc/api/vendor/cache/crass-1.0.8.gem",
                                                                         "D\tsrc/api/vendor/cache/crass-1.0.9.gem")
    end

    it 'does nothing when declined' do
      allow(input).to receive(:gets).and_return("n\n")
      expect(check.resolve(check.run, input: input, output: stdout)).to eq(1)
      expect(git_output('status', '--porcelain')).to be_empty
    end

    it 'does not prompt without a terminal' do
      allow(input).to receive(:tty?).and_return(false)
      exit_code = nil
      expect { exit_code = check.resolve(check.run, input: input, output: stdout) }.to output(/--apply/).to_stderr
      expect(exit_code).to eq(1)
    end

    it 'refuses to overwrite local changes to the lockfile' do
      File.write(File.join(repo_dir, 'src/api/Gemfile.lock'), 'local')
      expect { check.resolve(check.run, apply: true, input: input, output: stdout) }.to raise_error(described_class::Error, /local changes/)
    end
  end
end
