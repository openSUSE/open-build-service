RSpec.describe Notification do
  let(:payload) { { comment: 'SuperFakeComment', requestid: 1 } }
  let(:delete_package_event) { Event::DeletePackage.new(payload) }

  describe '#event' do
    subject { create(:notification_for_package, :rss_notification, event_type: 'Event::DeletePackage', event_payload: payload).event }

    it { expect(subject.class).to eq(delete_package_event.class) }
    it { expect(subject.payload).to eq(delete_package_event.payload) }
  end

  describe 'relationship with users' do
    let(:regular_user) { create(:confirmed_user, login: 'foo') }
    let(:notification) { create(:notification_for_request, :rss_notification, subscriber: regular_user) }

    it { expect(regular_user.notifications).to include(notification) }
  end

  describe 'relationship with groups' do
    let(:test_group) { create(:group, title: 'my_test_group') }
    let(:notification) { create(:notification_for_request, :rss_notification, subscriber: test_group) }

    it { expect(test_group.notifications).to include(notification) }
  end

  describe '#user_active?' do
    subject { rss_notification.user_active? }

    let(:rss_notification) { create(:notification_for_request, :rss_notification, subscriber: test_user) }

    context 'when subscriber is away' do
      let(:test_user) { create(:dead_user, login: 'foo') }

      it { expect(subject).to be_falsey }
    end

    context 'when subscribe logged in recently' do
      let(:test_user) { create(:confirmed_user, login: 'foo') }

      it { expect(subject).to be_truthy }
    end
  end

  describe '#any_user_in_group_active?' do
    subject { rss_notification.any_user_in_group_active? }

    let(:rss_notification) { create(:notification_for_request, :rss_notification, subscriber: test_group) }
    let(:test_group) { create(:group) }

    before do
      test_group.add_user(test_user)
    end

    context 'no active user in the group' do
      let!(:test_user) { create(:dead_user, login: 'foo') }

      it { expect(subject).to be_falsey }
    end

    context 'active user in the group' do
      let!(:test_user) { create(:confirmed_user, login: 'foo') }

      it { expect(subject).to be_truthy }
    end
  end

  describe 'Instrumentation' do
    let!(:test_user) { create(:confirmed_user, login: 'foo') }
    let!(:web_notification) { create(:notification_for_request, :web_notification, subscriber: test_user) }

    before do
      allow(RabbitmqBus).to receive(:send_to_bus).with('metrics', 'notification,action=read value=1')
    end

    context 'if delivered change, we should track it' do
      before do
        web_notification.delivered = true
      end

      it do
        web_notification.save
        expect(RabbitmqBus).to have_received(:send_to_bus).with('metrics', 'notification,action=read value=1')
      end
    end

    context 'if delivered does not change, we should not track it' do
      before do
        web_notification.title = 'FOO FOO'
      end

      it do
        web_notification.save
        expect(RabbitmqBus).not_to have_received(:send_to_bus).with('metrics', 'notification,action=read value=1')
      end
    end
  end

  describe 'NotificationBsRequest source and target versions' do
    let(:user) { create(:confirmed_user, login: 'subscriber') }
    let(:target_project) { create(:project, name: 'target_project') }
    let(:source_project) { create(:project, :as_submission_source, name: 'source_project') }
    let(:target_package) { create(:package, name: 'target_package', project: target_project) }
    let(:source_package) { create(:package, name: 'source_package', project: source_project) }
    let(:submit_request) do
      create(:bs_request_with_submit_action,
             target_package: target_package,
             source_package: source_package)
    end
    let(:notification) { create(:notification_for_request, notifiable: submit_request, subscriber: user) }

    before do
      User.session = user
      Flipper.enable(:package_version_tracking)
      source_project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      target_project.update_column(:anitya_distribution_name, 'openSUSE') # rubocop:disable Rails/SkipsModelValidations
      create(:package_version_local, version: '1.0.0', package: source_package)
      create(:package_version_local, version: '2.5.1', package: target_package)
    end

    after do
      User.session = nil
      Flipper.disable(:package_version_tracking)
    end

    it 'includes the version in request_source and request_target' do
      expect(notification.request_source).to eq("#{source_project.name} / #{source_package.name} (1.0.0)")
      expect(notification.request_target).to eq("#{target_project.name} / #{target_package.name} (2.5.1)")
    end
  end
end
