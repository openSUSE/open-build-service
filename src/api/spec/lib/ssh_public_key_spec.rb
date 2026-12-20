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

    # The identity and the other small-order points: signatures for
    # such keys can be forged without a private key.
    it 'rejects small-order ed25519 keys' do
      small_order_ed25519_points.each do |point|
        expect { described_class.parse(ed25519_key_line(point)) }.to raise_error(described_class::InvalidKey)
      end
    end

    it 'rejects non-canonical ed25519 keys' do
      non_canonical_ed25519_points.each do |point|
        expect { described_class.parse(ed25519_key_line(point)) }.to raise_error(described_class::InvalidKey)
      end
    end

    it 'rejects an ed25519 key that is not a point on the curve' do
      expect { described_class.parse(ed25519_key_line('0200000000000000000000000000000000000000000000000000000000000000')) }
        .to raise_error(described_class::InvalidKey)
    end

    it 'rejects an rsa key with an even modulus' do
      expect { described_class.parse(rsa_key_line((1 << 2047) + 2)) }.to raise_error(described_class::InvalidKey)
      expect(described_class.parse(rsa_key_line((1 << 2047) + 3)).type).to eq('ssh-rsa')
    end

    it 'rejects an ecdsa key whose point is not on the curve' do
      point = "\x04".b + ("\x01".b * 64)
      blob = SshWireFormat.encode_string('ecdsa-sha2-nistp256') + SshWireFormat.encode_string('nistp256') +
             SshWireFormat.encode_string(point)

      expect { described_class.parse("ecdsa-sha2-nistp256 #{Base64.strict_encode64(blob)}") }
        .to raise_error(described_class::InvalidKey)
    end
  end

  def small_order_ed25519_points
    %w[
      0100000000000000000000000000000000000000000000000000000000000000
      c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a
      0000000000000000000000000000000000000000000000000000000000000080
      26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05
      ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f
      26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc85
      0000000000000000000000000000000000000000000000000000000000000000
      c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac03fa
    ]
  end

  # y = p, y = p + 1 and y = 2^255 - 1, plus the identity with the
  # x sign bit set.
  def non_canonical_ed25519_points
    %w[
      edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f
      eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f
      ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f
      0100000000000000000000000000000000000000000000000000000000000080
    ]
  end

  def ed25519_key_line(point_hex)
    blob = SshWireFormat.encode_string('ssh-ed25519') + SshWireFormat.encode_string([point_hex].pack('H*'))
    "ssh-ed25519 #{Base64.strict_encode64(blob)}"
  end

  def rsa_key_line(modulus)
    blob = SshWireFormat.encode_string('ssh-rsa') + mpint(65_537) + mpint(modulus)
    "ssh-rsa #{Base64.strict_encode64(blob)}"
  end

  def mpint(value)
    hex = value.to_s(16)
    hex = "0#{hex}" if hex.length.odd?
    bytes = [hex].pack('H*')
    bytes = "\x00".b + bytes if bytes.getbyte(0) >= 0x80
    SshWireFormat.encode_string(bytes)
  end
end
