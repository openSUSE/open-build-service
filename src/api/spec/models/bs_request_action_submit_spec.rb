RSpec.describe BsRequestActionSubmit do
  let(:target_project) { create(:project, name: 'target_project') }
  let(:source_project) { create(:project, :as_submission_source, name: 'source_project') }
  let(:target_package) { create(:package, name: 'target_package', project: target_project) }
  let(:source_package) { create(:package, name: 'source_package', project: source_project) }
  let(:submit_action) do
    create(:bs_request_action_submit,
           source_project: source_project.name,
           source_package: source_package.name,
           target_project: target_project.name,
           target_package: target_package.name)
  end

  describe '#source_package_latest_local_version' do
    context 'when the source project does not have an anitya distribution name' do
      it 'returns nil' do
        expect(submit_action.source_package_latest_local_version).to be_nil
      end
    end

    context 'when the source project has an anitya distribution name' do
      before do
        source_project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      end

      context 'when the source package has no latest local version' do
        it 'returns nil' do
          expect(submit_action.source_package_latest_local_version).to be_nil
        end
      end

      context 'when the source package has a latest local version' do
        let!(:local_version) { create(:package_version_local, version: '1.0.0', package: source_package) }

        it 'returns the version' do
          expect(submit_action.source_package_latest_local_version).to eq('1.0.0')
        end
      end
    end
  end

  # Only test the happy path as the implementation is identical to #source_package_latest_local_version which is fully tested above.
  describe '#target_package_latest_local_version' do
    context 'when the target project has an anitya distribution name' do
      before do
        target_project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      end

      context 'when the target package has a latest local version' do
        let!(:local_version) { create(:package_version_local, version: '2.5.1', package: target_package) }

        it 'returns the version' do
          expect(submit_action.target_package_latest_local_version).to eq('2.5.1')
        end
      end
    end
  end
end
