require 'webmock/rspec'

RSpec.describe IssueTracker do
  describe '.update_all_issues' do
    let!(:issue_tracker) { create(:issue_tracker, enable_fetch: true) }

    before do
      allow(IssueTracker).to receive(:find_by).and_return(issue_tracker)
      allow(issue_tracker).to receive(:update_issues)

      IssueTracker.update_all_issues
    end

    it 'updates the issues' do
      expect(issue_tracker).to have_received(:update_issues)
    end
  end

  describe '#update_issues_github' do
    let!(:issue_tracker) { create(:issue_tracker, enable_fetch: true, url: 'http://api.a-fake-url.com/repos/openSUSE/open-build-service/issues') }
    let!(:issue) do
      # This line is necessary to prevent the issue after_create method from querying github
      allow_any_instance_of(Issue).to receive(:fetch_issues)
      create(:issue, name: '3628', issue_tracker: issue_tracker)
    end

    context 'with a 200 response from github' do
      include_context 'a github issue response'

      before do
        stub_request(:get, /api.a-fake-url.com*/).to_return(body: github_issues_json, status: 200)

        issue_tracker.update_issues_github
      end

      it 'updates issue' do
        issue.reload
        expect(issue.summary).to eq('[ci] Trying fix flickering test in test_helper')
      end
    end

    context 'with a 404 response from github' do
      subject do
        issue_tracker.update_issues_github
      end

      before do
        stub_request(:get, /api.a-fake-url.com*/).to_return(status: 404)
      end

      it 'returns nil' do
        expect(subject).to be_nil
      end
    end
  end

  describe '#fetch_issues' do
    context 'for an IssueTracker with kind == "bugzilla"' do
      subject { issue_tracker.fetch_issues }

      let!(:issue_tracker) do
        create(
          :issue_tracker,
          kind: 'bugzilla',
          enable_fetch: true,
          url: 'http://api.a-fake-url.com/repos/openSUSE/open-build-service/issues'
        )
      end
      let!(:issue) do
        # This line is necessary to prevent the issue after_create method from querying github
        allow_any_instance_of(Issue).to receive(:fetch_issues)
        create(:issue, name: '3628', issue_tracker: issue_tracker)
      end
      let(:xmlrpc_client_class) { class_double(XMLRPC::Client) }
      let(:xmlrpc_client) { instance_double(XMLRPC::Client) }
      let(:fake_xmlrpc_client_proxy_class) do
        Class.new(XMLRPC::Client::Proxy) do # Dynamic class to allow stubbing methods handled via method_missing
          def get; end
        end
      end
      let(:xmlrpc_client_proxy) { instance_double(fake_xmlrpc_client_proxy_class) }

      before do
        allow(xmlrpc_client_class).to receive(:new2).and_return(xmlrpc_client)

        allow(xmlrpc_client).to receive(:timeout=)
        allow(xmlrpc_client).to receive(:user=)
        allow(xmlrpc_client).to receive(:password=)
        allow(xmlrpc_client).to receive(:proxy).with('Bug').and_return(xmlrpc_client_proxy)

        allow(xmlrpc_client_proxy).to receive(:get) { xmlrpc_client.call('Bug.get') } # Stub the proxy#get method (dynamic via method_missing)

        allow(xmlrpc_client).to receive(:call).with('Bug.get').and_raise(Errno::ECONNRESET)
      end

      it { is_expected.to be_falsey }
    end

    context 'for an IssueTracker with kind == "bugzilla" answering' do
      let!(:issue_tracker) { create(:issue_tracker, name: 'example_bugzilla', kind: 'bugzilla', enable_fetch: true) }
      let(:fake_bugzilla_server_class) do
        Class.new do
          def get(_args); end
        end
      end
      let(:bugzilla_server) { instance_double(fake_bugzilla_server_class) }

      before do
        allow_any_instance_of(Issue).to receive(:fetch_issues)
        allow(issue_tracker).to receive(:bugzilla_server).and_return(bugzilla_server)
      end

      context 'with more issues than fit into one request' do
        let(:requested_ids) { [] }

        before do
          65.times { |i| create(:issue, name: (1000 + i).to_s, issue_tracker: issue_tracker) }
          allow(bugzilla_server).to receive(:get) do |args|
            requested_ids << args[:ids]
            { 'bugs' => [], 'faults' => [] }
          end

          issue_tracker.fetch_issues
        end

        it 'requests at most 64 issues at once' do
          expect(requested_ids.map(&:size)).to eq([64, 1])
        end

        it 'requests every issue once' do
          expect(requested_ids.flatten).to match_array((1000..1064).map(&:to_s))
        end
      end

      context 'with an issue' do
        let!(:issue) { create(:issue, name: '1234', issue_tracker: issue_tracker) }

        before do
          allow(bugzilla_server).to receive(:get).and_return('bugs' => [{ 'id' => 1234, 'is_open' => true, 'assigned_to' => 'nobody@example.com',
                                                                          'creation_time' => Time.current, 'summary' => 'A bug' }],
                                                             'faults' => [])
          issue_tracker.fetch_issues
        end

        it 'updates the issue and its updated_at' do
          expect(issue.reload).to have_attributes(state: 'OPEN', summary: 'A bug', updated_at: be_present)
        end
      end

      context 'with faults for issues which do not exist or we can not see' do
        let!(:issue) { create(:issue, name: '1234', issue_tracker: issue_tracker) }

        before do
          allow(bugzilla_server).to receive(:get).and_return('bugs' => [], 'faults' => [{ 'id' => 1234, 'faultCode' => 102, 'faultString' => 'not authorized' }])
          issue_tracker.fetch_issues
        end

        it 'does not request them again with the stateless issues' do
          expect(issue.reload.state).to eq('UNKNOWN')
          expect(issue_tracker.issues.stateless).to be_empty
        end
      end

      context 'with an error' do
        before do
          create(:issue, name: '1234', issue_tracker: issue_tracker)
          allow(bugzilla_server).to receive(:get).and_raise(Errno::ECONNRESET)
          allow(Rails.logger).to receive(:error)
        end

        it 'logs how many issues were skipped' do
          expect(issue_tracker.fetch_issues).to be(false)
          expect(Rails.logger).to have_received(:error).with('Skipped fetching 1 issues of the issue tracker example_bugzilla from Bugzilla')
        end
      end
    end
  end
end
