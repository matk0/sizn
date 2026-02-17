ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "capybara/rails"
require "selenium-webdriver"

begin
  require "capybara-screenshot"
  require "capybara-screenshot/minitest"
rescue LoadError
  puts "capybara-screenshot not available, screenshots will be disabled"
end

# Configure Capybara
# Register custom server to silence Puma output
Capybara.register_server :puma_quiet do |app, port, host, **options|
  require 'rack/handler/puma'
  Rack::Handler::Puma.run(app, Host: host, Port: port, Verbose: false, Silent: true, **options)
end

Capybara.server = :puma_quiet
Capybara.disable_animation = true

Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless')
  options.add_argument('--disable-gpu')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1400,1000')
  
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--disable-gpu')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1400,1000')
  
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.default_driver = :selenium_chrome_headless
Capybara.javascript_driver = :selenium_chrome_headless

# Use non-headless mode for debugging
if ENV['HEADLESS'] == 'false'
  Capybara.default_driver = :selenium_chrome
  Capybara.javascript_driver = :selenium_chrome
end

# Configure capybara-screenshot if available
if defined?(Capybara::Screenshot)
  Capybara::Screenshot.register_driver(:selenium_chrome_headless) do |driver, path|
    driver.save_screenshot(path)
  end

  Capybara::Screenshot.register_driver(:selenium_chrome) do |driver, path|
    driver.save_screenshot(path)
  end

  Capybara::Screenshot.autosave_on_failure = true
end

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
    
    # API Authentication helpers
    def auth_headers_for(user)
      token = "#{user.id}:#{user.email}:#{Time.current.to_i}"
      {
        'Accept' => 'application/json',
        'Content-Type' => 'application/json',
        'Authorization' => "Bearer #{token}"
      }
    end
    
    def json_response
      JSON.parse(response.body)
    end
  end
end

# Configure system tests
class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium_chrome_headless
end
