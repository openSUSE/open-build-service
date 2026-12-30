# Job to sync (create/update/delete) upstream versions for all packages
class SyncUpstreamPackageVersionJob < ApplicationJob
  RETRYABLE_EXCEPTIONS = [Errno::ECONNRESET, Net::OpenTimeout, Net::ReadTimeout, EOFError].freeze
  RETRY_WAIT_TIMES = { 1 => 0, 2 => 1.minute, 3 => 2.minutes, 4 => 5.minutes, 5 => 10.minutes }.freeze

  retry_on(*RETRYABLE_EXCEPTIONS, wait: ->(executions) { RETRY_WAIT_TIMES.fetch(executions) }, attempts: 6)

  queue_as :slow_user

  include PackageVersionLabeler

  def perform(project_name: nil)
    if project_name.present?
      create_for_project(project_name: project_name)
    else
      create_for_all_projects_with_anitya_distribtion_name
    end
  end

  private

  def create_for_project(project_name:)
    project = Project.find_by_name(project_name)
    return if project.blank?

    distribution_name = project.anitya_distribution_name
    PackageVersionUpstream.where(package_id: project.packages.ids).delete_all && return if distribution_name.blank?

    project.packages.each do |package|
      next if package.anitya_ignore

      create_upstream_package_versions(package_name: package.name, distribution_name: distribution_name, package_ids: [package.id], anitya_prerelease: project.anitya_prerelease)
    end

    project.update!(anitya_distribution_synced_at: Time.current)
  end

  def create_for_all_projects_with_anitya_distribtion_name
    package_and_distro_name_grouped_on_package_ids = Project.where.not(anitya_distribution_name: [nil, ''])
                                                            .joins(:packages).where(packages: { anitya_ignore: false })
                                                            .select('projects.anitya_distribution_name AS anitya_distribution_name',
                                                                    'packages.name AS package_name',
                                                                    'packages.id AS project_package_id',
                                                                    'projects.id AS project_id',
                                                                    'projects.anitya_prerelease AS anitya_prerelease')
                                                            .group_by do |s|
      [s.anitya_distribution_name, s.package_name, s.anitya_prerelease]
    end

    package_and_distro_name_grouped_on_package_ids.each do |(distribution_name, package_name, anitya_prerelease), projects|
      package_ids = projects.map(&:project_package_id)
      create_upstream_package_versions(package_name:, distribution_name:, package_ids:, anitya_prerelease:)

      Project.where(id: projects.map(&:project_id)).distinct.find_each do |project|
        project.update!(anitya_distribution_synced_at: Time.current)
      end
    end
  end

  def create_upstream_package_versions(package_name:, distribution_name:, package_ids:, anitya_prerelease:)
    response = fetch_upstream_package_info(package_name: package_name, distribution_name: distribution_name)

    # When we get empty result, we can’t rely on the past information we stored in the database anymore
    PackageVersionUpstream.where(package_id: package_ids).delete_all if response&.dig('total_items')&.zero?

    upstream_version = extract_version(response, anitya_prerelease)

    upsert_package_versions(package_ids, upstream_version) if upstream_version.present?
    update_package_version_labels(package_ids: package_ids)
  end

  def upsert_package_versions(package_ids, upstream_version)
    package_ids.each do |package_id|
      package_version_upstream = PackageVersionUpstream.find_or_create_by(version: upstream_version, package_id: package_id)
      package_version_upstream.touch if package_version_upstream.persisted? # rubocop:disable Rails/SkipsModelValidations
    end
  end

  def fetch_upstream_package_info(package_name:, distribution_name:)
    url = URI.parse("https://release-monitoring.org/api/v2/packages/?name=#{package_name}&distribution=#{distribution_name}")
    response = Net::HTTP.get_response(url)
    JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)
  end

  def extract_version(response, anitya_prerelease)
    return if response.nil?

    response.dig('items', 0, anitya_prerelease ? 'version' : 'stable_version')
  end
end
