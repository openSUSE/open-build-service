RSpec.describe SyncLocalPackageVersionJob do
  let(:project) { create(:project, name: 'factory') }
  let!(:package) { create(:package, name: 'hello', project: project) }

  def sourceinfo_xml(versions)
    infos = versions.map do |package_name, version|
      version_tag = version.nil? ? '' : "<version>#{version}</version>"
      "<sourceinfo package=\"#{package_name}\">#{version_tag}</sourceinfo>"
    end
    "<sourceinfolist>#{infos.join}</sourceinfolist>"
  end

  describe '.request_for' do
    around do |example|
      original_adapter = ActiveJob::Base.queue_adapter
      ActiveJob::Base.queue_adapter = :test
      example.run
    ensure
      ActiveJob::Base.queue_adapter = original_adapter
    end

    context 'when the project does not have an anitya distribution name' do
      it 'does not enqueue the job' do
        expect { described_class.request_for(package) }.not_to have_enqueued_job(described_class)
      end
    end

    context 'when the project has an anitya distribution name' do
      before do
        project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      end

      it 'enqueues the job for the package' do
        expect { described_class.request_for(package) }.to have_enqueued_job(described_class).with(project.name, package_name: package.name)
      end

      it 'enqueues the job only once within the throttle period' do
        expect do
          described_class.request_for(package)
          described_class.request_for(package)
        end.to have_enqueued_job(described_class).exactly(:once)
      end

      it 'enqueues the job again once the throttle period is over' do
        described_class.request_for(package)

        travel_to(described_class::REQUEST_THROTTLE.from_now + 1.second) do
          expect { described_class.request_for(package) }.to have_enqueued_job(described_class)
        end
      end
    end
  end

  describe '#perform' do
    context 'when the project no longer exists' do
      it 'skips syncing local package versions' do
        expect { described_class.perform_now('deleted-project') }.not_to raise_error
      end
    end

    context 'when the project does not have an anitya distribution name' do
      before do
        create(:package_version_local, version: '1.0.0', package: package)
      end

      it 'removes the existing local versions' do
        expect { described_class.perform_now(project.name) }.to change(PackageVersionLocal, :count).from(1).to(0)
      end
    end

    context 'when the project has an anitya distribution name' do
      let!(:another_package) { create(:package, name: 'world', project: project) }

      before do
        project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      end

      context 'when syncing a single package' do
        before do
          allow(Backend::Api::Sources::Package).to receive(:files)
            .with(project.name, package.name, view: :info, parse: 1)
            .and_return(sourceinfo_xml('hello' => '2.12.2'))
        end

        it 'creates the local version of the package' do
          described_class.perform_now(project.name, package_name: package.name)

          expect(package.reload.latest_local_version).to have_attributes(version: '2.12.2')
        end

        it 'labels the package' do
          described_class.perform_now(project.name, package_name: package.name)

          expect(package.reload.labels.map { |label| label.label_template.name }).to contain_exactly('No Upstream')
        end
      end

      context 'when syncing the whole project' do
        before do
          allow(Backend::Api::Sources::Project).to receive(:packages)
            .with(project.name, view: :info, parse: 1)
            .and_return(sourceinfo_xml('hello' => '2.12.2', 'world' => '1.0', 'not_in_db' => '3.0'))
        end

        it 'creates the local versions of the known packages' do
          described_class.perform_now(project.name)

          expect(PackageVersionLocal.all).to contain_exactly(have_attributes(package_id: package.id, version: '2.12.2'),
                                                             have_attributes(package_id: another_package.id, version: '1.0'))
        end

        it 'updates the labels of all synced packages at once' do
          job = described_class.new(project.name)
          allow(job).to receive(:update_package_version_labels)

          job.perform_now

          expect(job).to have_received(:update_package_version_labels).once.with(package_ids: contain_exactly(package.id, another_package.id))
        end
      end

      context 'when the backend does not provide a usable version' do
        before do
          allow(Backend::Api::Sources::Project).to receive(:packages)
            .and_return(sourceinfo_xml('hello' => 'unknown', 'world' => nil))
        end

        it 'does not create local versions' do
          expect { described_class.perform_now(project.name) }.not_to change(PackageVersionLocal, :count)
        end
      end

      context 'when the package no longer exists in the backend' do
        before do
          allow(Backend::Api::Sources::Package).to receive(:files).and_raise(Backend::NotFoundError, 'unknown package')
        end

        it 'discards the job' do
          expect { described_class.perform_now(project.name, package_name: package.name) }.not_to raise_error
        end
      end
    end
  end
end
