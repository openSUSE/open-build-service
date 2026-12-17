RSpec.describe Webui::PackageVersionsHelper do
  describe '#package_versions_text' do
    let(:project) { create(:project, name: 'base_project') }
    let(:package) { create(:package, project: project, name: 'aut') }
    let(:package_link) { 'https://release-monitoring.org/distro/openSUSE/search/aut' }
    let(:search_link) { 'https://release-monitoring.org/projects/search/?pattern=aut' }
    let(:text) { package_versions_text(package.reload) }

    before do
      project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      create(:package_version_local, package: package, version: '4.0')
    end

    context 'when there is no upstream version' do
      it { expect(text).to have_text('4.0 (no upstream)') }
      it { expect(text).to have_link('no upstream', href: search_link) }
    end

    context 'when the upstream version is the same as the local one' do
      before { create(:package_version_upstream, package: package, version: '4.0') }

      it { expect(text).to have_text('4.0 (up to date)') }
      it { expect(text).to have_link('up to date', href: package_link) }
    end

    context 'when there is a newer upstream version' do
      before { create(:package_version_upstream, package: package, version: '5.0') }

      it { expect(text).to have_text('4.0 (5.0 available)') }
      it { expect(text).to have_link('5.0 available', href: package_link) }
    end

    context 'when the package ignores Anitya' do
      before do
        create(:package_version_upstream, package: package, version: '5.0')
        package.update_column(:anitya_ignore, true) # rubocop:disable Rails/SkipsModelValidations
      end

      it { expect(text).to eq('4.0') }
    end

    context 'when the devel version differs' do
      let(:devel_package) { create(:package, name: 'aut_devel') }
      let!(:devel_version) { create(:package_version_local, package: devel_package, version: '5.0') }

      before { package.update(develpackage: devel_package) }

      it { expect(text).to have_text('4.0 (no upstream) · devel: 5.0') }
    end

    context 'when the labels beta is enabled' do
      before { Flipper.enable(:labels) }

      context 'and there is no upstream version' do
        it { expect(text).to have_text('4.0 (4.0)') }
        it { expect(text).to have_link('4.0', href: search_link) }
      end

      context 'and the upstream version is the same as the local one' do
        before { create(:package_version_upstream, package: package, version: '4.0') }

        it { expect(text).to have_link('4.0', href: package_link) }
      end

      context 'and there is a newer upstream version' do
        before { create(:package_version_upstream, package: package, version: '5.0') }

        it { expect(text).to have_text('4.0 (5.0 available)') }
        it { expect(text).to have_link('5.0 available', href: package_link) }
      end

      context 'and there are no versions at all' do
        before { PackageVersion.where(package: package).delete_all }

        it { expect(text).to be_nil }
      end
    end
  end
end
