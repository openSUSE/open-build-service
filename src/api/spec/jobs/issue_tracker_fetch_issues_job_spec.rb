require 'webmock/rspec'

RSpec.describe IssueTrackerFetchIssuesJob, :vcr do
  include ActiveJob::TestHelper

  describe '#perform' do
    let(:issue_tracker) { create(:issue_tracker) }
    let!(:issue) { create(:issue, issue_tracker: issue_tracker) }

    before do
      allow(IssueTracker).to receive(:find_by).and_return(issue_tracker)
      allow(issue_tracker).to receive(:fetch_issues)
    end

    context 'without issue ids' do
      before { described_class.new.perform(issue_tracker.id) }

      it 'fetches all stateless issues' do
        expect(issue_tracker).to have_received(:fetch_issues).with(no_args)
      end
    end

    context 'with issue ids' do
      before { described_class.new.perform(issue_tracker.id, [issue.id]) }

      it 'fetches only those issues' do
        expect(issue_tracker).to have_received(:fetch_issues).with(contain_exactly(issue))
      end
    end

    context 'with ids of issues which do not exist anymore' do
      before { described_class.new.perform(issue_tracker.id, [-1]) }

      it 'fetches nothing' do
        expect(issue_tracker).not_to have_received(:fetch_issues)
      end
    end
  end
end
