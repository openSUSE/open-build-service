# Test vectors generated with OpenSSH ssh-keygen:
#   ssh-keygen -Y sign -f <key> -n 'Use your OBS account' data
# where data contains "(created): 1700000000" without a trailing newline.
# The wrong-namespace signatures use the namespace 'Wrong realm' instead.
module SshSignatureHelpers
  SSH_SIGNATURE_CREATED = 1_700_000_000

  ED25519_PUBLIC_KEY = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFZZxOmQHITLuZppE2buzvigZbeMBvKKK0CbsCw/C8RO obs-test-ed25519'.freeze
  ED25519_FINGERPRINT = 'SHA256:dj7O0zDqXMYc7f4gvzbFpOOkgm+bwYx0oM9hfgIhCro'.freeze
  ED25519_SIGNATURE = [
    'U1NIU0lHAAAAAQAAADMAAAALc3NoLWVkMjU1MTkAAAAgVlnE6ZAchMu5mmkTZu7O+KBlt4wG8oorQJuwLD8LxE4AAAAUVXNlIHlvdXIgT0JTIGFjY291bnQAAAAAAAAABnNoYTUxMgAA',
    'AFMAAAALc3NoLWVkMjU1MTkAAABA9E1Dn9SZjNtFKPaigqGoYCXCQCGMHD4r4+1NwFnhupnXvxDe698QPdp+85PwmInsKR3dvNUBWCieLhPlXo5hBg=='
  ].join.freeze
  ED25519_WRONG_NAMESPACE_SIGNATURE = [
    'U1NIU0lHAAAAAQAAADMAAAALc3NoLWVkMjU1MTkAAAAgVlnE6ZAchMu5mmkTZu7O+KBlt4wG8oorQJuwLD8LxE4AAAALV3JvbmcgcmVhbG0AAAAAAAAABnNoYTUxMgAAAFMAAAALc3No',
    'LWVkMjU1MTkAAABAGqCHYwLeDMPAuNUvBJkvpU0InvZLnM0bHYzJXXH9/YHyKTA0v96IGssr6sA4T5SJiatdqR+mkroipYny+7q1Dg=='
  ].join.freeze

  RSA_PUBLIC_KEY = [
    'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC5vGCpi32JaAfBNQOQzbnlHEj1I+yMdfqC74b3gMlmkMS272YMxsPO3wR5rtMGlSyEzYbWQMOPN4yBOvofT/aegZZaSfEv/UFQrfW7',
    'R20LZHWugqEI7cOj4DLG5LGTXJBKNcb0Q/hJxown+6dzFMPOCHrZNEhNYj3J1x1utx4rgvA+P7HZP+xoDgBSj4SVWpY+oSqKesjayrVbclMn7e7A8dyurADlv01UDGbxsWce0b939Kfe',
    'AXhGRhKoYMas6J19p/PzdTVuYT1ZE6D0h9XXpA8Nh8+gVq2P7yKP9NTYqwCBo/qUiuEfzbGDPViuHSeLcCu7IeSPlakU5xZ9zpQQ9/E5gCDn87CVa0ahgcxXh75FCMTjb2VolDH7FJIr',
    '7v6WldBdRupVxcoPJqjg1Uvb8MVObwrvTUhPGPeHe3piNq+DlpHDqwNJTUym2UY9zH0uUF3Y1W1ANgQZwBldDWjLb/q8dKkYJlBWa3+YBjWRnoT3UAH6lsDQLU5kFtAF66M= obs-tes',
    't-rsa'
  ].join.freeze
  RSA_SIGNATURE = [
    'U1NIU0lHAAAAAQAAAZcAAAAHc3NoLXJzYQAAAAMBAAEAAAGBALm8YKmLfYloB8E1A5DNueUcSPUj7Ix1+oLvhveAyWaQxLbvZgzGw87fBHmu0waVLITNhtZAw483jIE6+h9P9p6BllpJ',
    '8S/9QVCt9btHbQtkda6CoQjtw6PgMsbksZNckEo1xvRD+EnGjCf7p3MUw84Ietk0SE1iPcnXHW63HiuC8D4/sdk/7GgOAFKPhJValj6hKop6yNrKtVtyUyft7sDx3K6sAOW/TVQMZvGx',
    'Zx7Rv3f0p94BeEZGEqhgxqzonX2n8/N1NW5hPVkToPSH1dekDw2Hz6BWrY/vIo/01NirAIGj+pSK4R/NsYM9WK4dJ4twK7sh5I+VqRTnFn3OlBD38TmAIOfzsJVrRqGBzFeHvkUIxONv',
    'ZWiUMfsUkivu/paV0F1G6lXFyg8mqODVS9vwxU5vCu9NSE8Y94d7emI2r4OWkcOrA0lNTKbZRj3MfS5QXdjVbUA2BBnAGV0NaMtv+rx0qRgmUFZrf5gGNZGehPdQAfqWwNAtTmQW0AXr',
    'owAAABRVc2UgeW91ciBPQlMgYWNjb3VudAAAAAAAAAAGc2hhNTEyAAABlAAAAAxyc2Etc2hhMi01MTIAAAGAV6jWXktw/c/wXI4pd2fmFmb+VpjprtiYtaXhiW9RH0B6yebZWUP52enK',
    '2iHwrzbKX2B1EV50QK9Syl/NMK5O9HtRilW99sf5SN8jR5SRCbVVq/NaAqPFOG8nK7k/RsPcdmurpFYGN5QxbHjDn+6jt3O01te7ZoGoUBSp8NxuX2JCTqmNj9e7ar1D7T8xPEoEJKtW',
    '4/p74eiqWJ6/B0mAld4FLEwMd/hml84Af7Evj9u5bmY7Z+eBQmZmYF4U8twaumRMJ8WR4M+rxl6yuD23hYl5KTkCCtH7kVBxuAxy5ZJ/5lMb+Ly6Q7ldjZ0LxKxONKMCGkAmcwBZvdzW',
    'QTNYDP8GUk/RG+6HpFpRL4DAm2isxvCeiElwjyiWCKSAx6rrAUFSqarq3krnuogOOhk/Wffx3NukG+UW9VjNtH5XzoObnW7/IhDHq4daRQL06cT9rJLtSlZat+XeZEuQXf25c1oA6tUP',
    'z81Pb/PR1WC/6BNRIhTvlU6H+fKBDG0NbM/p'
  ].join.freeze

  ECDSA_PUBLIC_KEY = [
    'ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEAcjjbJhFJhB3+b+PsFa69uG9f/MF//MtjnkMmC2kzPdkc369BE/v2sgIxkCRbft6vE',
    'xjz4YgKTVrPkkEAs8dE= obs-test-ecdsa'
  ].join.freeze
  ECDSA_SIGNATURE = [
    'U1NIU0lHAAAAAQAAAGgAAAATZWNkc2Etc2hhMi1uaXN0cDI1NgAAAAhuaXN0cDI1NgAAAEEEQByONsmEUmEHf5v4+wVrr24b1/8wX/8y2OeQyYLaTM92Rzfr0ET+/ayAjGQJFt+3q8TG',
    'PPhiApNWs+SQQCzx0QAAABRVc2UgeW91ciBPQlMgYWNjb3VudAAAAAAAAAAGc2hhNTEyAAAAZAAAABNlY2RzYS1zaGEyLW5pc3RwMjU2AAAASQAAACEAzfFwu2ZJfpffsLfmAMfdXeXv',
    'eBfxr+sVHB6c3rFQDzEAAAAgQMwtw464KrrHmpUn5jSQG00/6jJHSrhLZ0OmSKnmNuo=HTTP_AUTHORIZATION'
  ].join.freeze

  def ssh_signature_header(login, signature: ED25519_SIGNATURE, created: SSH_SIGNATURE_CREATED)
    %(Signature keyId="#{login}",algorithm="ssh",headers="(created)",created=#{created},signature="#{signature}")
  end

  # Sets the Authorization header a client (osc, geectl) sends after
  # answering the Signature challenge. Travel to SSH_SIGNATURE_CREATED
  # in the example so the signature is inside the replay window.
  def login_with_ssh_signature(user, **)
    request.headers['HTTP_AUTHORIZATION'] = ssh_signature_header(user.login, **)
  end
end

RSpec.configure do |config|
  config.include SshSignatureHelpers
end
