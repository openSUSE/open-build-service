module Webui::PackageVersionsHelper
  def release_monitoring_package_link(package, text)
    release_monitoring_url = "https://release-monitoring.org/distro/#{package.project.anitya_distribution_name}/search/#{package.name}"
    link_to(text, release_monitoring_url, target: '_blank', rel: 'noopener')
  end

  def release_monitoring_search_link(package, text)
    release_monitoring_url = "https://release-monitoring.org/projects/search/?pattern=#{package.name}"
    link_to(text, release_monitoring_url, target: '_blank', rel: 'noopener')
  end

  def package_versions_text(package)
    local = package.latest_local_version&.version
    upstream = package.latest_upstream_version&.version

    return local if package.anitya_ignore

    # for users in the labels beta program we show
    # different text, since the version state is indicated by labels
    return package_versions_text_for_users_in_labels_beta(package:, local_version: local, upstream_version: upstream) if Flipper.enabled?(:labels, User.session)

    link = if upstream.blank?
             release_monitoring_search_link(package, 'no upstream')
           elsif local == upstream
             release_monitoring_package_link(package, 'up to date')
           else
             release_monitoring_package_link(package, "#{upstream} available")
           end

    safe_join([local, safe_join(['(', link, ')']), devel_version_text(package)].compact, ' ')
  end

  private

  def package_versions_text_for_users_in_labels_beta(package:, local_version:, upstream_version:)
    return if local_version.blank? && upstream_version.blank?

    link = if upstream_version.blank?
             release_monitoring_search_link(package, local_version)
           elsif local_version == upstream_version
             release_monitoring_package_link(package, local_version)
           else
             release_monitoring_package_link(package, "#{upstream_version} available")
           end

    safe_join([local_version, safe_join(['(', link, ')']), devel_version_text(package)].compact, ' ')
  end

  # Formats the devel package version if it differs from the current one.
  def devel_version_text(package)
    devel_version = package.devel_version_if_different
    return if devel_version.blank?

    "· devel: #{devel_version}"
  end
end
