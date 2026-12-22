# frozen_string_literal: true

Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  # Chrome for Testing version downloaded by selenium, the same in CI and locally: a new Chrome can't break the specs.
  # Capybara <= 3.40.0 fails with Chrome >= 158 ("* is not a valid URL"), raise it once a fixed capybara is released.
  options.browser_version = "157"
  options.add_argument("window-size=1400,1400")
  # This enables access to logs with `page.driver.manage.get_log(:browser)`
  options.add_option("goog:loggingPrefs", browser: "ALL", client: "ALL", driver: "ALL", server: "ALL")

  # Chrome won't work properly in a Docker container in sandbox mode
  #   because the user namespace is not enabled in the container by default
  options.add_argument("no-sandbox")

  # Run headless by default unless CHROME_HEADLESS specified
  options.add_argument("headless") unless ENV["CHROME_HEADLESS"] =~ /^(false|no|0)$/i

  # Disable /dev/shm use in CI. See https://gitlab.com/gitlab-org/gitlab-ee/issues/4252
  options.add_argument("disable-dev-shm-usage") if ENV["CI"] || ENV["CI_SERVER"]

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end
