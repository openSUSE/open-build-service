FactoryBot.define do
  factory :user_ssh_key do
    user { association :confirmed_user }
    title { 'laptop' }
    public_key { SshSignatureHelpers::ED25519_PUBLIC_KEY }
  end
end
