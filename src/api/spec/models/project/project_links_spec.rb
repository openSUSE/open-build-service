RSpec.describe Project do
  describe '#inherited_packages_with_versions' do
    subject(:packages_with_versions) { linked_project.inherited_packages_with_versions(inherited_packages) }

    let(:base_project) { create(:project, name: 'base_project') }
    let(:other_base_project) { create(:project, name: 'other_base_project') }
    let(:linked_project) { create(:project, name: 'linked_project', link_to: base_project) }
    let(:package) { create(:package, project: base_project, name: 'aut') }
    let(:package_without_version) { create(:package, project: base_project, name: 'bar') }
    let(:uninherited_package) { create(:package, project: base_project, name: 'baz') }
    let(:other_package) { create(:package, project: other_base_project, name: 'foo') }
    let(:inherited_packages) { [%w[aut base_project], %w[bar base_project], %w[foo other_base_project]] }

    before do
      create(:linked_project, project: linked_project, linked_db_project: other_base_project)
      package_without_version
      uninherited_package
      create(:package_version_local, package: package, version: '3.0', updated_at: 1.day.ago)
      create(:package_version_local, package: package, version: '4.0')
      create(:package_version_upstream, package: package, version: '4.1', updated_at: 1.day.ago)
      create(:package_version_upstream, package: package, version: '5.0')
      create(:package_version_local, package: other_package, version: '1.0')
    end

    context 'when none of the linked projects has an Anitya distribution' do
      it { expect(packages_with_versions).to be_nil }
    end

    context 'when a linked project has an Anitya distribution' do
      before do
        base_project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      end

      it 'returns its packages only' do
        expect(packages_with_versions).to eq(%w[aut base_project] => package, %w[bar base_project] => package_without_version)
      end

      it 'preloads the latest local and upstream versions' do
        aut = packages_with_versions[%w[aut base_project]]

        expect(aut.association(:latest_local_version)).to be_loaded
        expect(aut.association(:latest_upstream_version)).to be_loaded
      end

      it 'returns the latest local and upstream versions' do
        aut = packages_with_versions[%w[aut base_project]]

        expect(aut.latest_local_version.version).to eq('4.0')
        expect(aut.latest_upstream_version.version).to eq('5.0')
      end
    end

    context 'when all linked projects have an Anitya distribution' do
      before do
        base_project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
        other_base_project.update_column(:anitya_distribution_name, 'Fedora') # rubocop:disable Rails/SkipsModelValidations
      end

      it 'returns the packages of all of them' do
        expect(packages_with_versions.keys).to contain_exactly(%w[aut base_project], %w[bar base_project], %w[foo other_base_project])
      end
    end
  end
end
