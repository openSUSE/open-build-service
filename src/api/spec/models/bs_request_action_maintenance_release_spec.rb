RSpec.describe BsRequestActionMaintenanceRelease do
  describe '#check_action_permission!' do
    let(:maintainer) { create(:confirmed_user, login: 'maint_user') }
    let(:other_user) { create(:confirmed_user, login: 'other_user') }
    let(:source_project) { create(:project, name: 'home:maint_user:branches:OBS:Maintained', maintainer: maintainer) }
    let(:source_package) { create(:package, project: source_project, name: 'pkg') }
    let(:target_project) { create(:project, name: 'OBS:Update') }
    let(:action) do
      build(:bs_request_action_maintenance_release,
            source_project: source_project.name,
            source_package: source_package.name,
            target_project: target_project.name,
            target_package: source_package.name)
    end

    before do
      allow(action).to receive_messages(
        check_action_permission_source!: source_project,
        check_action_permission_target!: target_project,
        check_permissions!: nil
      )
    end

    context 'when user cannot modify the source package' do
      before { User.session = other_user }

      it 'raises LackingReleaseMaintainership' do
        expect { action.check_action_permission! }.to raise_error(BsRequestAction::Errors::LackingReleaseMaintainership)
      end
    end

    context 'when user can modify the source package' do
      before { User.session = maintainer }

      it 'does not raise LackingReleaseMaintainership' do
        expect { action.check_action_permission! }.not_to raise_error
      end
    end

    context 'when skip_source is true' do
      before { User.session = other_user }

      it 'does not raise LackingReleaseMaintainership' do
        expect { action.check_action_permission!(true) }.not_to raise_error
      end
    end
  end
end
