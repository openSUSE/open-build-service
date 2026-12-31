RSpec.describe BsRequestActionRelease do
  describe '#fill_acceptinfo' do
    let(:origin_project) { create(:project, name: 'Origin:Project') }
    let(:origin_package) { create(:package, project: origin_project, name: 'origin_pkg') }
    let(:target_project) { create(:project, name: 'Target:Project') }
    let!(:target_package) { create(:package, project: target_project, name: 'pkg') }
    let(:backend_package) { instance_double(BackendPackage, srcmd5: 'abc123', expandedmd5: 'def456') }
    let(:action) do
      build(:bs_request_action_release,
            source_project: origin_project.name,
            source_package: origin_package.name,
            target_project: target_project.name,
            target_package: 'pkg.1')
    end
    let(:acceptinfo) { { 'rev' => '1', 'srcmd5' => 'new123' } }

    before do
      allow(Package).to receive(:find_by_project_and_name).with(target_project.name, 'pkg').and_return(target_package)
      allow(target_package).to receive(:origin_container).and_return(origin_package)
      allow(origin_package).to receive(:backend_package).and_return(backend_package)
      action.fill_acceptinfo(acceptinfo)
    end

    it 'populates acceptinfo from origin_container without raising NameError' do
      expect(action.bs_request_action_accept_info).to have_attributes(
        oproject: origin_project.name, opackage: origin_package.name,
        osrcmd5: 'abc123', oxsrcmd5: 'def456'
      )
    end
  end
end
