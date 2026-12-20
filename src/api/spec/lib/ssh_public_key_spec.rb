RSpec.describe SshPublicKey do
  describe '.parse' do
    it 'parses an ed25519 key' do
      key = described_class.parse(SshSignatureHelpers::ED25519_PUBLIC_KEY)

      expect(key.type).to eq('ssh-ed25519')
      expect(key.comment).to eq('obs-test-ed25519')
    end

    it 'computes the fingerprint and canonical form' do
      key = described_class.parse(SshSignatureHelpers::ED25519_PUBLIC_KEY)

      expect(key.fingerprint).to eq(SshSignatureHelpers::ED25519_FINGERPRINT)
      expect(key.to_s).to eq(SshSignatureHelpers::ED25519_PUBLIC_KEY.split[0..1].join(' '))
    end

    it 'parses rsa and ecdsa keys' do
      expect(described_class.parse(SshSignatureHelpers::RSA_PUBLIC_KEY).type).to eq('ssh-rsa')
      expect(described_class.parse(SshSignatureHelpers::ECDSA_PUBLIC_KEY).type).to eq('ecdsa-sha2-nistp256')
    end

    it 'rejects blank and malformed keys' do
      ['', 'not a key', 'ssh-ed25519 not!base64', 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5'].each do |line|
        expect { described_class.parse(line) }.to raise_error(described_class::InvalidKey)
      end
    end

    it 'rejects a key whose blob type does not match the declared type' do
      line = SshSignatureHelpers::ED25519_PUBLIC_KEY.sub('ssh-ed25519', 'ssh-rsa')

      expect { described_class.parse(line) }.to raise_error(described_class::InvalidKey)
    end

    it 'rejects unsupported key types' do
      line = 'sk-ssh-ed25519@openssh.com AAAAC3NzaC1lZDI1NTE5AAAAIFZZxOmQHITLuZppE2buzvigZbeMBvKKK0CbsCw/C8RO'

      expect { described_class.parse(line) }.to raise_error(described_class::InvalidKey)
    end

    it 'rejects more than one key line' do
      two_keys = [SshSignatureHelpers::ED25519_PUBLIC_KEY, SshSignatureHelpers::RSA_PUBLIC_KEY].join("\n")

      expect { described_class.parse(two_keys) }.to raise_error(described_class::InvalidKey)
    end

    it 'rejects a private key' do
      expect { described_class.parse('-----BEGIN OPENSSH PRIVATE KEY-----') }
        .to raise_error(described_class::InvalidKey)
    end
  end
end
