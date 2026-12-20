# An OpenSSH public key line ("<type> <base64> [comment]") as users
# paste it from their ~/.ssh/*.pub file, parsed and validated.
# Only key types whose SSH signatures can be verified are accepted;
# anything else (certificates, security keys, unknown types) is
# rejected at registration instead of failing at login time.
class SshPublicKey # rubocop:disable Metrics/ClassLength
  class InvalidKey < StandardError; end

  SUPPORTED_TYPES = %w[ssh-ed25519 ssh-rsa ecdsa-sha2-nistp256 ecdsa-sha2-nistp384 ecdsa-sha2-nistp521].freeze
  ECDSA_CURVES = {
    'ecdsa-sha2-nistp256' => { name: 'nistp256', openssl_name: 'prime256v1', point_bytes: 65, digest: 'SHA256' },
    'ecdsa-sha2-nistp384' => { name: 'nistp384', openssl_name: 'secp384r1', point_bytes: 97, digest: 'SHA384' },
    'ecdsa-sha2-nistp521' => { name: 'nistp521', openssl_name: 'secp521r1', point_bytes: 133, digest: 'SHA512' }
  }.freeze
  RSA_DIGESTS = { 'rsa-sha2-256' => 'SHA256', 'rsa-sha2-512' => 'SHA512' }.freeze
  MINIMUM_RSA_BITS = 2048
  MAXIMUM_RSA_BITS = 8192
  MAXIMUM_RSA_EXPONENT_BITS = 256

  attr_reader :type, :blob, :comment

  def self.parse(line)
    new(line)
  end

  def initialize(line)
    raise InvalidKey, 'not an OpenSSH public key' if line.to_s.strip.match?(/\n.*\S/m)

    parts = line.to_s.strip.split(/\s+/, 3)
    @type, encoded, @comment = parts
    raise InvalidKey, 'not an OpenSSH public key' unless SUPPORTED_TYPES.include?(@type) && encoded.present?

    @blob = decode_blob(encoded)
    @fields = parse_blob
  end

  # The canonical key line, without the comment.
  def to_s
    "#{type} #{Base64.strict_encode64(blob)}"
  end

  def fingerprint
    "SHA256:#{Base64.strict_encode64(Digest::SHA256.digest(blob)).delete_suffix('=')}"
  end

  # Verifies an SSH signature (algorithm name and signature blob as
  # carried inside an SSHSIG) over data. Returns false for every
  # signature that does not verify, including unsupported signature
  # algorithms such as ssh-rsa (SHA-1).
  def verify(signature_algorithm, signature, data)
    case type
    when 'ssh-ed25519' then verify_ed25519(signature_algorithm, signature, data)
    when 'ssh-rsa' then verify_rsa(signature_algorithm, signature, data)
    else verify_ecdsa(signature_algorithm, signature, data)
    end
  rescue OpenSSL::OpenSSLError, SshWireFormat::InvalidData
    false
  end

  private

  def decode_blob(encoded)
    Base64.strict_decode64(encoded)
  rescue ArgumentError
    raise InvalidKey, 'public key is not valid base64'
  end

  def parse_blob
    reader = SshWireFormat::Reader.new(blob)
    raise InvalidKey, 'key type does not match the key blob' unless reader.read_string == type

    fields = case type
             when 'ssh-ed25519' then parse_ed25519(reader)
             when 'ssh-rsa' then parse_rsa(reader)
             else parse_ecdsa(reader)
             end
    reader.expect_eof!
    fields
  rescue SshWireFormat::InvalidData => e
    raise InvalidKey, e.message
  end

  def parse_ed25519(reader)
    key = reader.read_string
    raise InvalidKey, 'invalid ed25519 key' unless key.bytesize == 32

    { key: key }
  end

  def parse_rsa(reader)
    exponent = reader.read_mpint
    modulus = reader.read_mpint
    valid = exponent >= 3 && exponent.odd? && exponent.num_bits <= MAXIMUM_RSA_EXPONENT_BITS &&
            modulus.num_bits.between?(MINIMUM_RSA_BITS, MAXIMUM_RSA_BITS) && exponent < modulus
    raise InvalidKey, 'invalid rsa key' unless valid

    { exponent: exponent, modulus: modulus }
  end

  def parse_ecdsa(reader)
    curve = ECDSA_CURVES.fetch(type)
    raise InvalidKey, 'invalid ecdsa curve' unless reader.read_string == curve[:name]

    point = reader.read_string
    raise InvalidKey, 'invalid ecdsa point' unless point.bytesize == curve[:point_bytes] && point.getbyte(0) == 0x04
    raise InvalidKey, 'ecdsa point is not on the curve' unless on_curve?(curve, point)

    { point: point }
  end

  def on_curve?(curve, point)
    group = OpenSSL::PKey::EC::Group.new(curve[:openssl_name])
    OpenSSL::PKey::EC::Point.new(group, OpenSSL::BN.new(point, 2)).on_curve?
  rescue OpenSSL::OpenSSLError
    false
  end

  def verify_ed25519(signature_algorithm, signature, data)
    return false unless signature_algorithm == 'ssh-ed25519' && signature.bytesize == 64

    OpenSSL::PKey.new_raw_public_key('ED25519', @fields[:key]).verify(nil, signature, data)
  end

  def verify_rsa(signature_algorithm, signature, data)
    digest = RSA_DIGESTS[signature_algorithm]
    return false unless digest

    rsa_public_key.verify(OpenSSL::Digest.new(digest), signature, data)
  end

  def verify_ecdsa(signature_algorithm, signature, data)
    return false unless signature_algorithm == type

    reader = SshWireFormat::Reader.new(signature)
    der = OpenSSL::ASN1::Sequence.new([OpenSSL::ASN1::Integer.new(reader.read_mpint),
                                       OpenSSL::ASN1::Integer.new(reader.read_mpint)]).to_der
    reader.expect_eof!
    ecdsa_public_key.verify(OpenSSL::Digest.new(ECDSA_CURVES.fetch(type)[:digest]), der, data)
  end

  def rsa_public_key
    algorithm = OpenSSL::ASN1::Sequence.new([OpenSSL::ASN1::ObjectId.new('rsaEncryption'), OpenSSL::ASN1::Null.new(nil)])
    key = OpenSSL::ASN1::Sequence.new([OpenSSL::ASN1::Integer.new(@fields[:modulus]),
                                       OpenSSL::ASN1::Integer.new(@fields[:exponent])])
    OpenSSL::PKey.read(subject_public_key_info(algorithm, key.to_der))
  end

  def ecdsa_public_key
    curve = ECDSA_CURVES.fetch(type)
    algorithm = OpenSSL::ASN1::Sequence.new([OpenSSL::ASN1::ObjectId.new('id-ecPublicKey'),
                                             OpenSSL::ASN1::ObjectId.new(curve[:openssl_name])])
    OpenSSL::PKey.read(subject_public_key_info(algorithm, @fields[:point]))
  end

  def subject_public_key_info(algorithm, key_bytes)
    OpenSSL::ASN1::Sequence.new([algorithm, OpenSSL::ASN1::BitString.new(key_bytes)]).to_der
  end
end
