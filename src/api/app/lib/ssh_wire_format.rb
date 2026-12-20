# Reader for the SSH binary packet format (RFC 4251 section 5):
# strings are a uint32 length followed by that many bytes, mpints
# are strings holding a two's complement integer.
module SshWireFormat
  class InvalidData < StandardError; end

  class Reader
    def initialize(bytes)
      @bytes = bytes.b
      @offset = 0
    end

    def read_string
      length = read_uint32
      raise InvalidData, 'truncated string' if @offset + length > @bytes.bytesize

      value = @bytes.byteslice(@offset, length)
      @offset += length
      value
    end

    def read_uint32
      raise InvalidData, 'truncated uint32' if @offset + 4 > @bytes.bytesize

      value = @bytes.byteslice(@offset, 4).unpack1('N')
      @offset += 4
      value
    end

    # Returns the non-negative integer an mpint encodes. Negative
    # values and non-canonical encodings (unnecessary leading zero
    # bytes) are rejected: neither occurs in a valid key or signature.
    def read_mpint
      bytes = read_string
      return 0 if bytes.empty?

      first = bytes.getbyte(0)
      raise InvalidData, 'negative mpint' if first >= 0x80
      raise InvalidData, 'non-canonical mpint' if first.zero? && (bytes.bytesize == 1 || bytes.getbyte(1) < 0x80)

      OpenSSL::BN.new(bytes, 2)
    end

    def eof?
      @offset == @bytes.bytesize
    end

    def expect_eof!
      raise InvalidData, 'trailing data' unless eof?
    end
  end

  def self.encode_string(bytes)
    [bytes.bytesize].pack('N') + bytes.b
  end
end
