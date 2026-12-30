RSpec.describe SshSignature do
  describe '.verify' do
    it 'verifies an ed25519 signature made by ssh-keygen' do
      expect(described_class.verify(SshSignatureHelpers::ED25519_PUBLIC_KEY, SshSignatureHelpers::ED25519_SIGNATURE, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(true)
    end

    it 'verifies an rsa signature made by ssh-keygen' do
      expect(described_class.verify(SshSignatureHelpers::RSA_PUBLIC_KEY, SshSignatureHelpers::RSA_SIGNATURE, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(true)
    end

    it 'verifies an ecdsa signature made by ssh-keygen' do
      expect(described_class.verify(SshSignatureHelpers::ECDSA_PUBLIC_KEY, SshSignatureHelpers::ECDSA_SIGNATURE, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(true)
    end

    it 'rejects a signature made for another namespace' do
      expect(described_class.verify(SshSignatureHelpers::ED25519_PUBLIC_KEY, SshSignatureHelpers::ED25519_WRONG_NAMESPACE_SIGNATURE, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(false)
    end

    it 'rejects a signature over another created value' do
      expect(described_class.verify(SshSignatureHelpers::ED25519_PUBLIC_KEY, SshSignatureHelpers::ED25519_SIGNATURE, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED + 1)).to be(false)
    end

    it 'rejects a signature from another key' do
      expect(described_class.verify(SshSignatureHelpers::RSA_PUBLIC_KEY, SshSignatureHelpers::ED25519_SIGNATURE, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(false)
    end

    # R is the base point and S is 1, so this verifies for the
    # identity public key without any private key. The key must be
    # rejected instead of the signature being accepted.
    it 'rejects a forged signature for the identity ed25519 key' do
      expect(described_class.verify(identity_ed25519_key, forged_identity_signature,
                                    created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(false)
    end

    it 'rejects malformed signatures' do
      ['', 'not!base64', Base64.strict_encode64('garbage')].each do |signature|
        expect(described_class.verify(SshSignatureHelpers::ED25519_PUBLIC_KEY, signature, created: SshSignatureHelpers::SSH_SIGNATURE_CREATED)).to be(false)
      end
    end
  end

  describe '.fingerprint' do
    it 'returns the fingerprint of the signing key' do
      expect(described_class.fingerprint(SshSignatureHelpers::ED25519_SIGNATURE)).to eq(SshSignatureHelpers::ED25519_FINGERPRINT)
    end

    it 'returns nil for malformed signatures' do
      expect(described_class.fingerprint('garbage')).to be_nil
    end
  end

  describe '.parse_authorization' do
    let(:invalid_headers) do
      ['Signature keyId="hans",algorithm="hmac-sha256",headers="(created)",created=1,signature="x"',
       'Signature keyId="hans",algorithm="ssh",headers="(request-target)",created=1,signature="x"',
       'Signature keyId="hans",algorithm="ssh",headers="(created)",created=soon,signature="x"',
       'Signature algorithm="ssh",headers="(created)",created=1,signature="x"',
       'Basic aGFuczpwYXNz']
    end

    it 'parses the header clients send' do
      parsed = described_class.parse_authorization(ssh_signature_header('hans'))

      expect(parsed).to eq(login: 'hans', created: SshSignatureHelpers::SSH_SIGNATURE_CREATED, signature: SshSignatureHelpers::ED25519_SIGNATURE)
    end

    it 'rejects other algorithms, headers and malformed values' do
      invalid_headers.each do |header|
        expect(described_class.parse_authorization(header)).to be_nil
      end
    end
  end

  def identity_ed25519_key
    'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
  end

  def forged_identity_signature
    [
      'U1NIU0lHAAAAAQAAADMAAAALc3NoLWVkMjU1MTkAAAAgAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUVXNlIHlvdXIgT0JTIGFjY291bnQAAAAAAAAABnNoYTUxMgAA',
      'AFMAAAALc3NoLWVkMjU1MTkAAABAWGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=='
    ].join
  end
end
