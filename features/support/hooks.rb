# Before and After hooks for Cucumber scenarios

Before do |scenario|
  # Clean database state
  DatabaseCleaner.start
end

After do |scenario|
  # Clean up after each scenario
  DatabaseCleaner.clean
  
  # Take screenshot on failure
  if scenario.failed?
    screenshot_and_save_page
  end
  
  # Clean up any open modals
  if page.current_path && Capybara.current_driver == :selenium_chrome_headless
    begin
      page.execute_script(<<~JS)
        try {
          const modal = document.querySelector('[data-modal-url-target="modal"]');
          if (modal && !modal.classList.contains('hidden')) {
            modal.classList.add('hidden');
          }
          
          // Clear modal content
          const modalContent = document.querySelector('[data-modal-url-target="content"]');
          if (modalContent) {
            modalContent.innerHTML = '';
          }
          
          // Reset modal controller state
          const modalController = document.querySelector('[data-controller*="modal-url"]');
          if (modalController) {
            modalController.setAttribute('data-modal-url-open-value', 'false');
            modalController.setAttribute('data-modal-url-url-value', '');
          }
          
          // Clear any localStorage or sessionStorage if available
          if (typeof(Storage) !== "undefined" && window.localStorage) {
            localStorage.clear();
          }
          if (typeof(Storage) !== "undefined" && window.sessionStorage) {
            sessionStorage.clear();
          }
        } catch (e) {
          console.log('Cleanup error:', e);
        }
      JS
    rescue Selenium::WebDriver::Error::JavascriptError, Capybara::ElementNotFound, Selenium::WebDriver::Error::WebDriverError, Capybara::NotSupportedByDriverError
      # Ignore if page not available or elements don't exist
    end
  end
end

Before('@javascript') do
  Capybara.current_driver = :selenium_chrome_headless
end

After('@javascript') do
  Capybara.current_driver = Capybara.default_driver
end

# Slovak language support
Before('@sk') do
  I18n.locale = :sk
end

After('@sk') do
  I18n.locale = I18n.default_locale
end

# Freeze time for predictable tests
Before('@timecop') do
  Timecop.freeze(Time.current) if defined?(Timecop)
end

After('@timecop') do
  Timecop.return if defined?(Timecop)
end

# Helper to dismiss cookie banner before each scenario
Before do
  # This will be called after navigation in step definitions
end