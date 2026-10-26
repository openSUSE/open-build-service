require_relative 'conservative_update_check'

namespace :dev do
  desc 'Check that a Depfu update branch matches a conservative update (default base: origin/master). Fetch the refs first'
  # Rails is not needed to compare lockfiles
  task :conservative_update_check, %i[depfu_branch base_ref] do |_task, args| # rubocop:disable Rails/RakeEnvironment
    abort 'Usage: rake "dev:conservative_update_check[depfu_branch,base_ref]"' unless args[:depfu_branch]

    check = ConservativeUpdateCheck.new(depfu_ref: args[:depfu_branch], base_ref: args[:base_ref] || 'origin/master')
    result = check.run
    puts check.report(result)
    exit check.resolve(result)
  rescue ConservativeUpdateCheck::Error => e
    abort e.message
  end
end
