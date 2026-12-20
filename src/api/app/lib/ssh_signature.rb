# SSH signature authentication as spoken by osc and geectl: the
# server answers 401 with a Signature challenge, the client signs
# "(created): <unix time>" with ssh-keygen -Y sign (namespace = the
# realm, SSHSIG format) and retries with an Authorization header:
#
#   Signature keyId="<login>",algorithm="ssh",headers="(created)",
#             created=<unix time>,signature="<base64 SSHSIG>"
module SshSignature
  REALM = 'Use your OBS account'.freeze
  MAGIC = 'SSHSIG'.freeze
  HASH_ALGORITHM = 'sha512'.freeze
  PARAMETERS = %w[keyId algorithm headers created signature].freeze

  class << self
    # Parses an Authorization header value. Returns
    # { login:, created:, signature: } or nil for anything that is
    # not exactly the form clients send.
    def parse_authorization(header)
      scheme, rest = header.to_s.strip.split(/\s+/, 2)
      return unless scheme&.casecmp?('signature') && rest.present?

      parameters = parse_parameters(rest)
      return unless parameters && valid_parameters?(parameters)

      { login: parameters['keyId'], created: parameters['created'].to_i, signature: parameters['signature'] }
    end

    # The fingerprint of the key that made this signature, used to
    # look up the registered key. Nil for malformed signatures.
    def fingerprint(signature)
      parsed = parse_signature(signature)
      return unless parsed

      "SHA256:#{Base64.strict_encode64(Digest::SHA256.digest(parsed[:public_key_blob])).delete_suffix('=')}"
    end

    # Verifies a base64 SSHSIG over "(created): <created>" in the
    # realm namespace against a registered public key line.
    def verify(public_key, signature, created:)
      key = SshPublicKey.parse(public_key)
      parsed = parse_signature(signature)
      return false unless parsed && parsed[:public_key_blob] == key.blob
      return false unless parsed[:namespace] == REALM && parsed[:hash_algorithm] == HASH_ALGORITHM

      reader = SshWireFormat::Reader.new(parsed[:signature])
      algorithm = reader.read_string
      signature_bytes = reader.read_string
      reader.expect_eof!
      key.verify(algorithm, signature_bytes, signed_data(created))
    rescue SshPublicKey::InvalidKey, SshWireFormat::InvalidData
      false
    end

    private

    def signed_data(created)
      MAGIC + SshWireFormat.encode_string(REALM) + SshWireFormat.encode_string('') +
        SshWireFormat.encode_string(HASH_ALGORITHM) +
        SshWireFormat.encode_string(Digest::SHA512.digest("(created): #{created}"))
    end

    def parse_signature(signature)
      blob = Base64.strict_decode64(signature.to_s)
      return unless blob.start_with?(MAGIC)

      reader = SshWireFormat::Reader.new(blob.byteslice(MAGIC.bytesize..))
      return unless reader.read_uint32 == 1

      public_key_blob = reader.read_string
      namespace = reader.read_string
      reserved = reader.read_string
      hash_algorithm = reader.read_string
      signature_bytes = reader.read_string
      reader.expect_eof!
      return unless reserved.empty?

      { public_key_blob: public_key_blob, namespace: namespace, hash_algorithm: hash_algorithm, signature: signature_bytes }
    rescue ArgumentError, SshWireFormat::InvalidData
      nil
    end

    def valid_parameters?(parameters)
      parameters.keys.sort == PARAMETERS.sort &&
        parameters['algorithm'] == 'ssh' && parameters['headers'] == '(created)' &&
        parameters['keyId'].present? && parameters['signature'].present? &&
        parameters['created'].match?(/\A\d+\z/)
    end

    # Auth parameters: key=value pairs separated by commas, values
    # quoted strings or bare tokens. Duplicates are rejected.
    def parse_parameters(rest)
      parameters = {}
      scanner = StringScanner.new(rest)
      until scanner.eos?
        name, value = parse_parameter(scanner)
        return unless name && value && !parameters.key?(name)

        parameters[name] = value
        scanner.skip(/\s+/)
        break if scanner.eos?
        return unless scanner.scan(',')
      end
      parameters
    end

    def parse_parameter(scanner)
      scanner.skip(/\s+/)
      name = scanner.scan(/[A-Za-z][A-Za-z0-9]*/)
      return unless name && scanner.scan('=')

      value = scanner.scan('"') ? parse_quoted(scanner) : scanner.scan(/[^,\s]+/)
      [name, value]
    end

    def parse_quoted(scanner)
      value = +''
      until scanner.eos?
        char = scanner.getch
        case char
        when '"' then return value
        when '\\'
          escaped = scanner.getch
          return unless escaped

          value << escaped
        else
          value << char
        end
      end
      nil
    end
  end
end
