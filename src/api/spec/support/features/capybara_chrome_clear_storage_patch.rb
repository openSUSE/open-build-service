# Monkey patch for Capybara's Chrome session reset with Chromium >= 158.
#
# On every session reset, Capybara (3.40.0) calls the CDP command
# `Storage.clearDataForOrigin` with `origin: '*'`. Chromium 158 no longer
# accepts the wildcard and raises:
#
#   Selenium::WebDriver::Error::InvalidArgumentError: invalid argument: * is not a valid URL
#
# which makes every feature spec fail. We replace the wildcard with the origin
# of the Capybara app server, which is the only origin the specs use.
#
# This can be removed once Capybara ships a fix.

module CapybaraChromeClearStoragePatch
  private

  def execute_cdp(cmd, params = {})
    if cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'
      base_url = Capybara.current_session.server&.base_url
      params = params.merge(origin: base_url) if base_url
    end

    super
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeClearStoragePatch)
