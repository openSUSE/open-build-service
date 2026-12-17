# as our base helper
require 'rails_helper'

# for capybara rspec support
require 'support/capybara'

# helper methods for authentication in features tests
require 'support/features/features_authentication'
require 'support/features/features_attribute'

# Shared examples. Per recommendation of RSpec,
# https://www.relishapp.com/rspec/rspec-core/v/2-12/docs/example-groups/shared-examples
Dir['./spec/support/shared_examples/features/*.rb'].each { |example| require example }

# Monkey patch for Capybara's Chrome session reset with Chromium >= 158
require 'support/features/capybara_chrome_clear_storage_patch'

# retry failing rspec examples
require 'support/rebound'
