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
  # Primes up to 911: the small RSA factors to reject (below 752,
  # NIST SP 800-89 partial validation) and the prime exponents a
  # prime-power modulus of the maximum size can have.
  SMALL_PRIMES = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97,
                  101, 103, 107, 109, 113, 127, 131, 137, 139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193,
                  197, 199, 211, 223, 227, 229, 233, 239, 241, 251, 257, 263, 269, 271, 277, 281, 283, 293, 307,
                  311, 313, 317, 331, 337, 347, 349, 353, 359, 367, 373, 379, 383, 389, 397, 401, 409, 419, 421,
                  431, 433, 439, 443, 449, 457, 461, 463, 467, 479, 487, 491, 499, 503, 509, 521, 523, 541, 547,
                  557, 563, 569, 571, 577, 587, 593, 599, 601, 607, 613, 617, 619, 631, 641, 643, 647, 653, 659,
                  661, 673, 677, 683, 691, 701, 709, 719, 727, 733, 739, 743, 751, 757, 761, 769, 773, 787, 797,
                  809, 811, 821, 823, 827, 829, 839, 853, 857, 859, 863, 877, 881, 883, 887, 907, 911].freeze
  MAXIMUM_RSA_SMALL_FACTOR = 752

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
    raise InvalidKey, 'invalid rsa key' unless valid_rsa_key?(exponent, modulus)

    { exponent: exponent, modulus: modulus }
  end

  def valid_rsa_key?(exponent, modulus)
    exponent >= 3 && exponent.odd? && exponent.num_bits <= MAXIMUM_RSA_EXPONENT_BITS &&
      modulus.odd? && modulus.num_bits.between?(MINIMUM_RSA_BITS, MAXIMUM_RSA_BITS) && exponent < modulus &&
      valid_rsa_modulus?(modulus)
  end

  # A prime modulus, one with a small factor, or a prime power lets
  # anyone derive the private exponent from the public key alone
  # (the factorisation is public), so signatures can be forged.
  # Reject those classes (NIST SP 800-89 partial validation); a
  # modulus that is a product of two large primes, as ssh-keygen
  # generates, passes.
  def valid_rsa_modulus?(modulus)
    integer = modulus.to_i
    return false if SMALL_PRIMES.any? { |prime| prime < MAXIMUM_RSA_SMALL_FACTOR && (integer % prime).zero? }
    return false if probable_prime?(modulus)

    !perfect_power?(integer)
  end

  # Miller-Rabin compositeness test with a few fixed bases. A prime
  # modulus passes every base, so it is always rejected; a composite
  # that passes every base is only over-rejected. OpenSSL's prime
  # test is not used: it runs its full round count on a prime
  # modulus, which makes registering one burn seconds of CPU.
  def probable_prime?(modulus)
    odd_part = modulus.to_i - 1
    halvings = 0
    while odd_part.even?
      odd_part >>= 1
      halvings += 1
    end
    [2, 3, 5, 7].all? { |base| miller_rabin_pass?(modulus, base, odd_part, halvings) }
  end

  def miller_rabin_pass?(modulus, base, odd_part, halvings)
    value = OpenSSL::BN.new(base).mod_exp(odd_part.to_bn, modulus)
    return true if value.one? || value == modulus - 1

    (halvings - 1).times do
      value = value.mod_sqr(modulus)
      return true if value == modulus - 1
    end
    false
  end

  # A prime power p^k with k composite is also a prime power with a
  # prime exponent, and p below the small-factor bound is already
  # rejected above, which bounds the exponents to check.
  def perfect_power?(integer)
    maximum_exponent = integer.bit_length / 9
    SMALL_PRIMES.any? do |exponent|
      exponent <= maximum_exponent && integer_nth_root(integer, exponent)**exponent == integer
    end
  end

  def integer_nth_root(integer, exponent)
    root = nth_root_approximation(integer, exponent)
    loop do
      refined = (((exponent - 1) * root) + (integer / (root**(exponent - 1)))) / exponent
      break if refined >= root

      root = refined
    end
    root -= 1 while root**exponent > integer
    root += 1 while (root + 1)**exponent <= integer
    root
  end

  def nth_root_approximation(integer, exponent)
    shift = [integer.bit_length - 53, 0].max
    log2_root = (shift + Math.log2((integer >> shift).to_f)) / exponent
    scaled = (2.0**(log2_root - log2_root.floor + 53)).to_i
    approximation = log2_root.floor >= 53 ? scaled << (log2_root.floor - 53) : scaled >> (53 - log2_root.floor)
    # Start above the root so the Newton iteration converges downwards.
    approximation + (approximation >> 40) + 2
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
