RSpec.describe UserSshKeyPolicy do
  subject(:policy) { described_class.new(user, ssh_key) }

  let(:owner) { create(:confirmed_user) }
  let(:ssh_key) { create(:user_ssh_key, user: owner) }

  context 'when the user owns the key' do
    let(:user) { owner }

    it { expect(policy.create?).to be(true) }
    it { expect(policy.update?).to be(true) }
    it { expect(policy.destroy?).to be(true) }
  end

  context 'when another user, even an admin, manages the key' do
    let(:user) { create(:admin_user) }

    it { expect(policy.create?).to be(false) }
    it { expect(policy.update?).to be(false) }
    it { expect(policy.destroy?).to be(false) }
  end
end
