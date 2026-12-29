class IssueTrackerUpdateIssuesJob < ApplicationJob
  queue_as :issuetracking

  def perform(issue_tracker_id)
    issue_tracker = IssueTracker.find_by(id: issue_tracker_id)
    return unless issue_tracker

    issue_tracker.update_issues
    # New issues are fetched one by one when they are created, retry the ones which could not be fetched then
    issue_tracker.fetch_issues if issue_tracker.issues.stateless.exists?
  end
end
