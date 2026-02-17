# Helper methods that are available in all step definitions

module NavigationHelpers
  def path_to(page_name)
    case page_name
    when 'dashboard' then dashboard_path
    when 'home' then root_path
    when 'profile' then profile_path
    when 'login' then new_user_session_path
    when 'register' then new_user_registration_path
    when /^the food "(.*)" page$/ then food_path(Food.find_by!(name: $1))
    when /^the store "(.*)" page$/ then store_path(Store.find_by!(name: $1))
    else
      raise "Unknown page: #{page_name}. Available pages: dashboard, home, profile, login, register"
    end
  end
  
  def dismiss_cookie_banner
    if Capybara.current_driver == :selenium_chrome_headless
      page.execute_script(<<~JS)
        try {
          const banner = document.getElementById('cookie-banner');
          if (banner) banner.style.display = 'none';
          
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
    end
  rescue Selenium::WebDriver::Error::JavascriptError, Selenium::WebDriver::Error::WebDriverError, Capybara::NotSupportedByDriverError
    # Ignore if JavaScript is not available
  end
end

module ModalHelpers
  def wait_for_modal
    page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
  end
  
  def wait_for_modal_content(timeout: 10)
    # Wait for modal to be open and have content
    page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: timeout) &&
    page.has_css?('[data-modal-url-target="content"]', visible: true, wait: timeout)
  end
  
  def within_modal
    within('[data-modal-url-target="content"]') do
      yield
    end
  end
end

module WaitHelpers
  def wait_for_ajax
    Timeout.timeout(Capybara.default_max_wait_time) do
      loop until page.evaluate_script('jQuery.active').zero?
    end
  rescue
    # jQuery might not be available
  end
  
  def wait_for_turbo
    page.has_css?('turbo-frame[busy]', wait: 0.1)
    page.has_no_css?('turbo-frame[busy]', wait: 5)
  rescue
    # Turbo might not be on the page
  end
end

World(NavigationHelpers, ModalHelpers, WaitHelpers)