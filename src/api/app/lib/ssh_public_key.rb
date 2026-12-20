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
  # Ed25519 field prime, prime subgroup order and curve constant
  # (RFC 8032 section 5.1), for public key validation below.
  ED25519_PRIME = (2**255) - 19
  ED25519_ORDER = (2**252) + 27_742_317_777_372_353_535_851_937_790_883_648_493
  ED25519_D = (-121_665 * 121_666.pow(ED25519_PRIME - 2, ED25519_PRIME)) % ED25519_PRIME
  ED25519_SQRT_MINUS_ONE = 2.pow((ED25519_PRIME - 1) / 4, ED25519_PRIME)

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
    raise InvalidKey, 'invalid ed25519 key' unless key.bytesize == 32 && valid_ed25519_point?(key)

    { key: key }
  end

  # OpenSSL accepts any 32 bytes as an ed25519 public key, including
  # the identity and other small-order points, for which signatures
  # can be forged without a private key. Only accept the keys
  # ssh-keygen generates: a canonical encoding (y < p) of a
  # non-identity point in the prime-order subgroup. That also
  # rejects points that are not on the curve at all. Signature
  # verification itself stays with OpenSSL; this only validates the
  # registered key.
  def valid_ed25519_point?(key)
    point = decode_ed25519_point(key)
    return false unless point
    return false if point[0].zero? && point[1] == 1

    ed25519_identity?(ed25519_multiply(point, ED25519_ORDER))
  end

  # Decodes the compressed point form (RFC 8032 section 5.1.3) to
  # [x, y], or nil for a non-canonical encoding or a y coordinate
  # with no point on the curve.
  def decode_ed25519_point(key)
    sign = key.getbyte(31) >> 7
    y = key.bytes.reverse.reduce(0) { |value, byte| (value << 8) | byte } & ((1 << 255) - 1)
    return if y >= ED25519_PRIME

    x = ed25519_x_coordinate(y)
    x = ed25519_apply_sign(x, sign) if x
    [x, y] if x
  end

  def ed25519_apply_sign(x_coordinate, sign)
    return if x_coordinate.zero? && sign == 1

    x_coordinate.odd? == (sign == 1) ? x_coordinate : ED25519_PRIME - x_coordinate
  end

  # Recovers x from y via the curve equation, or nil when y has no
  # point on the curve.
  def ed25519_x_coordinate(y_coordinate)
    denominator = ((ED25519_D * y_coordinate * y_coordinate) + 1) % ED25519_PRIME
    return if denominator.zero?

    x_squared = ((y_coordinate * y_coordinate) - 1) * denominator.pow(ED25519_PRIME - 2, ED25519_PRIME) % ED25519_PRIME
    x = x_squared.pow((ED25519_PRIME + 3) / 8, ED25519_PRIME)
    x = (x * ED25519_SQRT_MINUS_ONE) % ED25519_PRIME unless (((x * x) - x_squared) % ED25519_PRIME).zero?
    x if (((x * x) - x_squared) % ED25519_PRIME).zero?
  end

  # Scalar multiplication in extended coordinates (x, y, x*y, 1),
  # used only for the subgroup check above.
  def ed25519_multiply(point, scalar)
    result = [0, 1, 0, 1]
    addend = [point[0], point[1], (point[0] * point[1]) % ED25519_PRIME, 1]
    while scalar.positive?
      result = ed25519_add(result, addend) if scalar.odd?
      addend = ed25519_add(addend, addend)
      scalar >>= 1
    end
    result
  end

  def ed25519_add(point, other)
    a = ((point[1] - point[0]) * (other[1] - other[0])) % ED25519_PRIME
    b = ((point[1] + point[0]) * (other[1] + other[0])) % ED25519_PRIME
    c = (2 * ED25519_D * point[2] * other[2]) % ED25519_PRIME
    d = (2 * point[3] * other[3]) % ED25519_PRIME
    e = (b - a) % ED25519_PRIME
    f = (d - c) % ED25519_PRIME
    g = (d + c) % ED25519_PRIME
    h = (b + a) % ED25519_PRIME
    [(e * f) % ED25519_PRIME, (g * h) % ED25519_PRIME, (e * h) % ED25519_PRIME, (f * g) % ED25519_PRIME]
  end

  def ed25519_identity?(point)
    point[0].zero? && point[1] == point[3]
  end

  def parse_rsa(reader)
    exponent = reader.read_mpint
    modulus = reader.read_mpint
    valid = exponent >= 3 && exponent.odd? && exponent.num_bits <= MAXIMUM_RSA_EXPONENT_BITS &&
            modulus.odd? && modulus.num_bits.between?(MINIMUM_RSA_BITS, MAXIMUM_RSA_BITS) && exponent < modulus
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
