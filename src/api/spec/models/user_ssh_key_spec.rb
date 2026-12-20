RSpec.describe UserSshKey do
  let(:user) { create(:confirmed_user) }

  describe 'validations' do
    it 'stores the canonical public key and its fingerprint' do
      key = described_class.create!(user: user, title: 'laptop', public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY)

      expect(key.public_key).to eq(SshSignatureHelpers::ED25519_PUBLIC_KEY.split[0..1].join(' '))
      expect(key.fingerprint).to eq(SshSignatureHelpers::ED25519_FINGERPRINT)
    end

    it 'defaults the title to the key comment' do
      key = described_class.create!(user: user, public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY)

      expect(key.title).to eq('obs-test-ed25519')
    end

    it 'rejects a malformed public key' do
      key = described_class.new(user: user, title: 'laptop', public_key: 'ssh-ed25519 garbage')

      expect(key).not_to be_valid
      expect(key.errors[:public_key]).to be_present
    end

    it 'rejects the same key twice for one user' do
      described_class.create!(user: user, title: 'laptop', public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY)
      duplicate = described_class.new(user: user, title: 'again', public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:fingerprint]).to be_present
    end

    it 'allows the same key for different users' do
      described_class.create!(user: user, title: 'laptop', public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY)
      other = described_class.new(user: create(:confirmed_user), title: 'laptop', public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY)

      expect(other).to be_valid
    end
  end

  describe '.authenticate' do
    let!(:key) { described_class.create!(user: user, title: 'laptop', public_key: SshSignatureHelpers::ED25519_PUBLIC_KEY) }

    it 'returns the key for a valid signature and stamps last_used_at' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        expect(described_class.authenticate(user.login, SshSignatureHelpers::SSH_SIGNATURE_CREATED, SshSignatureHelpers::ED25519_SIGNATURE)).to eq(key)
      end
      expect(key.reload.last_used_at).to be_present
    end

    it 'rejects an expired signature' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED + 301) do
        expect(described_class.authenticate(user.login, SshSignatureHelpers::SSH_SIGNATURE_CREATED, SshSignatureHelpers::ED25519_SIGNATURE)).to be_nil
      end
    end

    it 'rejects a signature from the future outside the window' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED - 301) do
        expect(described_class.authenticate(user.login, SshSignatureHelpers::SSH_SIGNATURE_CREATED, SshSignatureHelpers::ED25519_SIGNATURE)).to be_nil
      end
    end

    it 'rejects a signature for another namespace' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        expect(described_class.authenticate(user.login, SshSignatureHelpers::SSH_SIGNATURE_CREATED, SshSignatureHelpers::ED25519_WRONG_NAMESPACE_SIGNATURE)).to be_nil
      end
    end

    it 'rejects an unknown login and an unregistered key' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        expect(described_class.authenticate('nobody-here', SshSignatureHelpers::SSH_SIGNATURE_CREATED, SshSignatureHelpers::ED25519_SIGNATURE)).to be_nil
        expect(described_class.authenticate(create(:confirmed_user).login, SshSignatureHelpers::SSH_SIGNATURE_CREATED, SshSignatureHelpers::ED25519_SIGNATURE)).to be_nil
      end
    end
  end
end
