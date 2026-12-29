class IssueTrackerFetchIssuesJob < ApplicationJob
  queue_as :issuetracking

  # Without issue_ids, all the stateless issues of the issue tracker are fetched
  def perform(issue_tracker_id, issue_ids = nil)
    issue_tracker = IssueTracker.find_by(id: issue_tracker_id)
    return unless issue_tracker

    if issue_ids.nil?
      issue_tracker.fetch_issues
    else
      issues = issue_tracker.issues.where(id: issue_ids)
      issue_tracker.fetch_issues(issues) if issues.any?
    end
  end
end
