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

  before do
    allow(SyncLocalPackageVersionJob).to receive(:request_for)
  end

  describe '#source_package_latest_local_version' do
    context 'when the source project does not have an anitya distribution name' do
      it 'returns nil' do
        expect(submit_action.source_package_latest_local_version).to be_nil
      end

      it 'does not request a sync of the local version' do
        submit_action.source_package_latest_local_version

        expect(SyncLocalPackageVersionJob).not_to have_received(:request_for)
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

        it 'requests a sync of the local version' do
          submit_action.source_package_latest_local_version

          expect(SyncLocalPackageVersionJob).to have_received(:request_for).with(source_package)
        end
      end

      context 'when the source package has a latest local version' do
        let!(:local_version) { create(:package_version_local, version: '1.0.0', package: source_package) }

        it 'returns the version' do
          expect(submit_action.source_package_latest_local_version).to eq('1.0.0')
        end

        it 'does not request a sync of the local version' do
          submit_action.source_package_latest_local_version

          expect(SyncLocalPackageVersionJob).not_to have_received(:request_for)
        end
      end

      context 'when the source package does not exist' do
        before do
          submit_action.update_columns(source_package: 'non_existent_package', source_package_id: nil) # rubocop:disable Rails/SkipsModelValidations
        end

        it 'returns nil without requesting a sync' do
          expect(submit_action.source_package_latest_local_version).to be_nil
          expect(SyncLocalPackageVersionJob).not_to have_received(:request_for)
        end
      end
    end
  end

  # Only test the main paths as the implementation is identical to #source_package_latest_local_version which is fully tested above.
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

      context 'when the target package has no latest local version' do
        it 'returns nil and requests a sync of the local version' do
          expect(submit_action.target_package_latest_local_version).to be_nil
          expect(SyncLocalPackageVersionJob).to have_received(:request_for).with(target_package)
        end
      end
    end
  end
end
