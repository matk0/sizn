require "test_helper"

class ModalTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers
  test "opening interest modal from food show page" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    # Visit the food show page
    visit food_path(food)
    
    # Take screenshot of initial state
    screenshot_and_save_page
    
    # Verify we're on the food show page
    assert_text "Jablko"
    assert_text "Chcem Kúpiť"
    
    # Verify modal is initially hidden
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false)
    
    # Click the "Chcem Kúpiť" link
    click_link "Chcem Kúpiť"
    
    # Take screenshot after clicking
    screenshot_and_save_page
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Verify modal content is loaded
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Záujem o Jablko"
      assert_text "Chcete prejaviť záujem o kúpu produktu Jablko?"
    end
    
    # Verify URL has changed to modal URL
    assert_equal new_food_interest_path(food), current_path
    
    # Test closing modal with close button
    within('[data-modal-url-target="dialog"]') do
      click_button "Zavrieť"
    end
    
    # Verify modal is hidden again
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Verify URL is restored to original food page
    assert_equal food_path(food), current_path
  end
  
  test "submitting interest form in modal" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    visit food_path(food)
    
    # Open modal
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Submit the form (for logged-in user)
    within('[data-modal-url-target="content"]', wait: 5) do
      # Take screenshot before submitting
      screenshot_and_save_page
      
      click_button "Potvrdiť záujem"
    end
    
    # Take screenshot after submission
    screenshot_and_save_page
    
    # Verify we're on the modal URL during submission
    # (URL should change when modal opens)
    # Note: After form submission, the URL behavior depends on how the form handles success
  end
  
  test "modal accessibility and keyboard navigation" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    visit food_path(food)
    
    # Open modal
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Test ESC key closes modal
    page.driver.browser.action.send_keys(:escape).perform
    
    # Verify modal is hidden
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Test backdrop click closes modal
    click_link "Chcem Kúpiť"
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Click on backdrop (outside modal dialog) - use coordinates to avoid element interception
    page.execute_script(<<~JS)
      document.querySelector('[data-modal-url-target="backdrop"]').click();
    JS
    
    # Verify modal is hidden
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
  end
  
  test "modal handles network errors gracefully" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    visit food_path(food)
    
    # Mock a network error by intercepting the fetch request
    page.execute_script(<<~JS)
      const originalFetch = window.fetch;
      window.fetch = function(...args) {
        if (args[0].includes('interests')) {
          return Promise.reject(new Error('Network error'));
        }
        return originalFetch.apply(this, args);
      };
    JS
    
    # Open modal
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear with error content
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Take screenshot of error state
    screenshot_and_save_page
    
    # Should show error message
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Error loading content"
    end
  end
  
  private
  
  def screenshot_and_save_page
    timestamp = Time.current.strftime("%Y%m%d_%H%M%S_%L")
    test_name = name.gsub(/[^a-zA-Z0-9_]/, '_')
    filename = "#{test_name}_#{timestamp}.png"
    
    save_screenshot(filename)
    puts "Screenshot saved: #{filename}"
  end
end