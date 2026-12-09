require 'webmock/rspec'

RSpec.describe BsRequestActionWebuiInfosJob do
  include ActiveJob::TestHelper

  let(:source_project) { create(:project, name: 'source_project') }
  let(:source_package) { create(:package_with_file, name: 'source_package', project: source_project, file_content: 'b') }
  let(:target_project) { create(:project, name: 'target_project') }
  let(:target_package) { create(:package_with_file, name: 'target_package', project: target_project, file_content: 'a') }
  let(:request) do
    create(:bs_request_with_submit_action,
           source_package: source_package,
           target_package: target_package)
  end
  let(:request_action) { request.bs_request_actions.first }

  describe '#perform', :vcr do
    context 'for a target package' do
      subject { BsRequestActionWebuiInfosJob.new.perform(request_action) }

      let(:diff_result) do
        <<-DIFF
          @@ -1,1 +1,1 @@
          -a
          \\ No newline at end of file
          +b
          \\ No newline at end of file
        DIFF
      end

      it 'creates the diff' do
        # gsub because of rubocop Lint/Syntax error when using <<~
        # we need to upgrade to use ruby 2.5 parser first
        expect(subject).to include(diff_result.gsub('          ', ''))
      end
    end

    context 'with non existing target project' do
      subject { BsRequestActionWebuiInfosJob.new.perform(request.bs_request_actions.first) }

      let(:admin) { create(:admin_user) }
      let!(:request) do
        create(:bs_request_with_submit_action,
               source_project: source_project.name,
               source_package: source_package.name,
               target_project: target_project.name,
               target_package: target_package.name)
      end

      before do
        admin.run_as { target_project.destroy }
      end

      it { expect { subject }.not_to raise_error }
      it { expect(subject).to be_nil }
    end

    context 'with non existing source package' do
      subject { BsRequestActionWebuiInfosJob.new.perform(request.bs_request_actions.first) }

      let(:admin) { create(:admin_user) }
      let!(:request) do
        create(:bs_request_with_submit_action,
               source_project: source_project.name,
               source_package: source_package.name,
               target_project: target_project.name,
               target_package: target_package.name)
      end

      before do
        admin.run_as { source_package.destroy }
      end

      it { expect { subject }.not_to raise_error }
    end

    context 'for a superseded request' do
      let(:another_source_project) { create(:project, name: 'another_source_project') }
      let(:another_source_package) { create(:package_with_file, name: 'another_source_package', project: another_source_project, file_content: 'c') }
      let(:superseding_request) do
        create(:bs_request_with_submit_action,
               source_package: another_source_package,
               target_package: target_package)
      end
      let(:superseding_request_action) { superseding_request.bs_request_actions.first }

      let(:params) do
        {
          cmd: :diff,
          filelimit: 10_000,
          tarlimit: 10_000,
          rev: 0,
          orev: 0,
          oproject: source_project.name,
          opackage: source_package.name,
          view: 'xml',
          withissues: 1
        }
      end

      let(:path) { "#{CONFIG['source_url']}/source/#{another_source_project}/#{another_source_package}?#{params.to_param}" }

      before do
        request.update(superseded_by: superseding_request.number, state: :superseded)

        BsRequestActionWebuiInfosJob.new.perform(superseding_request_action)
      end

      # The Job always returns the result for the target package, therefore we need check for the request to be made
      it { expect(a_request(:post, path)).to have_been_made.once }
    end
  end

  # These examples stub the diff, so they don't talk to the backend
  describe '#perform with a failing diff' do
    subject { BsRequestActionWebuiInfosJob.new.perform(request_action) }

    let(:user) { create(:confirmed_user, :with_home) }
    let(:request) { create(:bs_request_with_submit_action, creator: user) }
    let(:request_action) { request.bs_request_actions.first }
    let(:error_message) { 'The diff call for home:user/package failed: tar: exit status 512' }
    let(:differ) { instance_double(BsRequestAction::Differ::ForSource) }

    before do
      allow(BsRequestAction::Differ::ForSource).to receive(:new).and_return(differ)
    end

    after do
      request_action.forget_diff_error
    end

    context 'when generating the diff fails' do
      before do
        allow(differ).to receive(:perform).and_raise(BsRequestAction::Errors::DiffError, error_message)
      end

      it 'remembers the error for the web UI' do
        subject
        expect(request_action.remembered_diff_error).to eq(error_message)
      end
    end

    context 'when generating the diff succeeds after it failed before' do
      before do
        request_action.remember_diff_error(error_message)
        allow(differ).to receive(:perform).and_return('')
      end

      it 'forgets the error' do
        subject
        expect(request_action.remembered_diff_error).to be_nil
      end
    end

    context 'when generating the diff for a tar file limit fails' do
      subject { BsRequestActionWebuiInfosJob.new.perform(request_action, tarlimit: 10_000) }

      before do
        allow(differ).to receive(:perform).and_raise(BsRequestAction::Errors::DiffError, error_message)
      end

      it 'remembers the error for that tar file limit' do
        subject
        expect(request_action.remembered_diff_error(tarlimit: 10_000)).to eq(error_message)
      end
    end
  end
end
