# A public SSH key a user registered for signature authentication.
# Deleting the key revokes it; there is no other credential state.
class UserSshKey < ApplicationRecord
  # How far the signed (created) value may drift from the server
  # clock. This bounds replay of a captured signature header.
  AUTHENTICATION_WINDOW = 5.minutes

  belongs_to :user, inverse_of: :user_ssh_keys

  before_validation :normalize_public_key

  validates :title, presence: true, length: { maximum: 255 }
  validates :public_key, presence: true, length: { maximum: 65_535 }
  validates :fingerprint, presence: true, length: { maximum: 255 }, uniqueness: { scope: :user_id }
  validate :public_key_must_parse

  # Returns the registered key when the signature authenticates the
  # login, stamping last_used_at, and nil otherwise. Unknown logins,
  # unregistered keys, expired signatures and bad signatures are
  # indistinguishable to the caller.
  def self.authenticate(login, created, signature)
    return if (Time.current.to_i - created).abs > AUTHENTICATION_WINDOW

    fingerprint = SshSignature.fingerprint(signature)
    return unless fingerprint

    key = joins(:user).find_by(users: { login: login }, fingerprint: fingerprint)
    return unless key && SshSignature.verify(key.public_key, signature, created: created)

    key.mark_used!
    key
  end

  def mark_used!
    update_columns(last_used_at: Time.current) # rubocop:disable Rails/SkipsModelValidations
  end

  def owned_by?(some_user)
    user == some_user
  end

  private

  def normalize_public_key
    parsed = parse_public_key
    return unless parsed

    self.public_key = parsed.to_s
    self.fingerprint = parsed.fingerprint
    self.title = (parsed.comment.presence || parsed.fingerprint).truncate(255, omission: '') if title.blank?
  end

  def public_key_must_parse
    errors.add(:public_key, 'is not a supported OpenSSH public key') unless parse_public_key
  end

  def parse_public_key
    return if public_key.blank?

    @parsed_public_key ||= {}
    @parsed_public_key[public_key] ||= SshPublicKey.parse(public_key)
  rescue SshPublicKey::InvalidKey
    nil
  end
end

# == Schema Information
#
# Table name: user_ssh_keys
#
#  id           :bigint           not null, primary key
#  fingerprint  :string(255)      not null, uniquely indexed => [user_id]
#  last_used_at :datetime
#  public_key   :text(65535)      not null
#  title        :string(255)      not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null, uniquely indexed => [fingerprint]
#
# Indexes
#
#  index_user_ssh_keys_on_user_id_and_fingerprint  (user_id,fingerprint) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
