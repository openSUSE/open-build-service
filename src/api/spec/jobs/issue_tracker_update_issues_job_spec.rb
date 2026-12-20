RSpec.describe IssueTrackerUpdateIssuesJob, :vcr do
  include ActiveJob::TestHelper

  describe '#perform' do
    let(:issue_tracker) { create(:issue_tracker) }

    before do
      allow(IssueTracker).to receive(:find_by).and_return(issue_tracker)
      allow(issue_tracker).to receive(:update_issues)
      allow(issue_tracker).to receive(:fetch_issues)
    end

    context 'without stateless issues' do
      before do
        IssueTrackerUpdateIssuesJob.new.perform(issue_tracker.id)
      end

      it 'updates the issues' do
        expect(issue_tracker).to have_received(:update_issues)
      end

      it 'does not fetch any issue' do
        expect(issue_tracker).not_to have_received(:fetch_issues)
      end
    end

    context 'with stateless issues' do
      before do
        create(:issue, issue_tracker: issue_tracker)
        IssueTrackerUpdateIssuesJob.new.perform(issue_tracker.id)
      end

      it 'fetches the stateless issues' do
        expect(issue_tracker).to have_received(:fetch_issues).with(no_args)
      end
    end
  end
end
