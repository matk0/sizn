require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
  
  # Helper method to wait for modal content to be fully loaded
  def wait_for_modal_content(timeout: 10)
    # Wait for modal to be open and have content
    page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: timeout) &&
    page.has_css?('[data-modal-url-target="content"]', visible: true, wait: timeout)
  end
  
  # Setup method to hide cookie banner for tests
  def setup
    super
  end
  
  # Helper method to dismiss cookie banner if present
  def dismiss_cookie_banner
    page.execute_script(<<~JS)
      try {
        const cookieBanner = document.getElementById('cookie-banner');
        if (cookieBanner) {
          cookieBanner.style.display = 'none';
        }
        
        // Set cookie consent in localStorage to prevent banner from showing
        if (typeof(Storage) !== "undefined" && window.localStorage) {
          localStorage.setItem('cookieConsent', JSON.stringify({
            necessary: true,
            functional: true,
            analytics: true,
            timestamp: new Date().toISOString()
          }));
        }
      } catch (e) {
        console.log('Cookie banner dismiss error:', e);
      }
    JS
  rescue Selenium::WebDriver::Error::JavascriptError, Selenium::WebDriver::Error::WebDriverError
    # Ignore errors if localStorage is not available
  end
  
  teardown do
    # More thorough cleanup between tests
    page.execute_script(<<~JS)
      try {
        // Close any open modals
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
  rescue Selenium::WebDriver::Error::JavascriptError, Capybara::ElementNotFound, Selenium::WebDriver::Error::WebDriverError
    # Ignore errors if page is not available or elements don't exist
  end
end
