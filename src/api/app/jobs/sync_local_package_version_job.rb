class SyncLocalPackageVersionJob < ApplicationJob
  RETRYABLE_EXCEPTIONS = [Errno::ECONNRESET, Net::OpenTimeout, Net::ReadTimeout, EOFError].freeze
  RETRY_WAIT_TIMES = { 1 => 0, 2 => 1.minute, 3 => 2.minutes, 4 => 5.minutes, 5 => 10.minutes }.freeze
  REQUEST_THROTTLE = 15.minutes
  INVALID_VERSIONS = %w[unknown MACRO].freeze

  retry_on(*RETRYABLE_EXCEPTIONS, wait: ->(executions) { RETRY_WAIT_TIMES.fetch(executions) }, attempts: 6)
  # The package was removed between enqueuing and performing the job
  discard_on Backend::NotFoundError

  queue_as :slow_user

  include PackageVersionLabeler

  # Schedule a sync for a package lacking a local version, at most once per REQUEST_THROTTLE.
  # Meant to be called from read paths (e.g. rendering requests), so it never talks to the backend itself.
  def self.request_for(package)
    return if package.project.anitya_distribution_name.blank?
    return unless Rails.cache.write("sync_local_package_version:#{package.id}", true, unless_exist: true, expires_in: REQUEST_THROTTLE)

    perform_later(package.project.name, package_name: package.name)
  end

  def perform(project_name, package_name: nil)
    project = Project.find_by_name(project_name)
    return if project.blank?

    distribution_name = project.anitya_distribution_name
    PackageVersionLocal.where(package_id: project.packages.ids).delete_all && return if distribution_name.blank?

    create_package_version_local(project: project, package_name: package_name)
  end

  private

  def create_package_version_local(project:, package_name:)
    sourceinfos = Nokogiri::XML(fetch_info(project_name: project.name, package_name: package_name)).xpath('//sourceinfo[@package]')
    packages = project.packages.where(name: sourceinfos.pluck('package')).index_by(&:name)

    synced_package_ids = sourceinfos.filter_map do |sourceinfo|
      next unless (package = packages[sourceinfo['package']])
      next unless (version = valid_version(sourceinfo.at('version')&.content))

      package_version_local = PackageVersionLocal.find_or_create_by(version: version, package: package)
      package_version_local.touch if package_version_local.persisted? # rubocop:disable Rails/SkipsModelValidations
      package.id
    end

    update_package_version_labels(package_ids: synced_package_ids) if synced_package_ids.any?
  end

  def fetch_info(project_name:, package_name:)
    if package_name
      Backend::Api::Sources::Package.files(project_name, package_name, view: :info, parse: 1)
    else
      Backend::Api::Sources::Project.packages(project_name, view: :info, parse: 1)
    end
  end

  def valid_version(version)
    version unless version.blank? || INVALID_VERSIONS.include?(version)
  end
end
