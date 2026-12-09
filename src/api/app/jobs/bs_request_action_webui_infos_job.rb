# This job requests the source diff from the backend, which
# can take a long time depending on the differences. The next time a User views
# this BsRequest it's already available then. Kind of like warming up the diff
# 'cache' on the backend.
#
# triggered by RequestController#request_create when a BsRequest is created

class BsRequestActionWebuiInfosJob < ApplicationJob
  queue_as :quick

  def perform(bs_request_action, tarlimit: nil)
    # We don't need to do an access check as this is only for warming the cache in the backend
    source_package_names = BsRequestAction::Differ::SourcePackageFinder.new(
      bs_request_action: bs_request_action,
      options: { skip_access_check: true }
    ).all
    for_superseded_requests(bs_request_action, source_package_names)
    for_tar_file_limit(bs_request_action, source_package_names, tarlimit) if tarlimit
    for_target_package(bs_request_action, source_package_names)
  end

  private

  # Generating a diff that fails never fills the backend's cache, so remember the error for the
  # web UI. Missing projects or packages are reported by the web UI itself.
  def silent(bs_request_action, superseded_bs_request_action: nil, tarlimit: nil)
    yield
    bs_request_action.forget_diff_error(superseded_bs_request_action:, tarlimit:)
  rescue BsRequestAction::Errors::DiffError => e
    bs_request_action.remember_diff_error(e.message, superseded_bs_request_action:, tarlimit:)
  rescue Project::UnknownObjectError, Package::UnknownObjectError
    # as this is only for caching, we can ignore these errors
  end

  def for_target_package(bs_request_action, source_package_names)
    silent(bs_request_action) do
      BsRequestAction::Differ::ForSource.new(
        bs_request_action: bs_request_action,
        source_package_names: source_package_names,
        options: { view: 'xml', withissues: 1 }
      ).perform
    end
  end

  def for_superseded_requests(bs_request_action, source_package_names)
    superseded_requests = bs_request_action.bs_request.superseding
    superseded_requests.each do |superseded_request|
      for_a_superseded_request(superseded_request, bs_request_action, source_package_names)
    end
  end

  def for_a_superseded_request(superseded_request, bs_request_action, source_package_names)
    superseded_bs_request_action = bs_request_action.find_action_with_same_target(superseded_request)
    silent(bs_request_action, superseded_bs_request_action:) do
      BsRequestAction::Differ::ForSource.new(
        bs_request_action: bs_request_action,
        source_package_names: source_package_names,
        options: { superseded_bs_request_action: superseded_bs_request_action, view: 'xml', withissues: 1 }
      ).perform
    end
  end

  def for_tar_file_limit(bs_request_action, source_package_names, tarlimit)
    silent(bs_request_action, tarlimit:) do
      BsRequestAction::Differ::ForSource.new(
        bs_request_action: bs_request_action,
        source_package_names: source_package_names,
        options: { view: 'xml', withissues: 1, tarlimit: tarlimit }.compact
      ).perform
    end
  end
end
