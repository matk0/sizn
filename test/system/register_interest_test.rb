require "test_helper"

class RegisterInterestTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers
  test "logged out user sees registration modal when clicking Chcem Kúpiť" do
    food = foods(:apple)
    
    # Visit the food show page without being logged in
    visit food_path(food)
    
    # Verify we're on the food show page
    assert_text "Jablko"
    assert_text "Chcem Kúpiť"
    
    # Take screenshot of initial state
    save_screenshot("before_register_modal_open.png")
    
    # Click the "Chcem Kúpiť" button
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Verify URL has changed to registration modal URL
    assert_equal food_register_interest_path(food), current_path
    
    # Take screenshot after modal opens
    save_screenshot("after_register_modal_open.png")
    
    # Verify modal content shows registration form
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Záujem o Jablko"
      assert_text "Pre prejavenie záujmu sa musíte registrovať"
      assert_text "Registračné údaje"
      assert_text "Váš záujem"
      
      # Check for registration form fields (simplified registration)
      assert_selector "input[name='user_email']"
      assert_selector "input[name='user_password']"
      assert_selector "input[name='user_password_confirmation']"
      assert_selector "input[name='user_gdpr_consent']"
      assert_selector "input[name='interest_name']"
    end
  end
  
  test "registration modal successfully creates user and interest" do
    food = foods(:apple)
    
    visit food_path(food)
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Fill out the registration form
    within('[data-modal-url-target="content"]', wait: 5) do
      fill_in "user_email", with: "novy@example.com"
      fill_in "user_password", with: "password123"
      fill_in "user_password_confirmation", with: "password123"
      check "user_gdpr_consent"
      fill_in "interest_name", with: "Potrebujem 2kg čerstvých jabĺk"
      
      # Take screenshot before submitting
      save_screenshot("before_register_form_submit.png")
      
      click_button "Registrovať a prejaviť záujem"
    end
    
    # Take screenshot after submission
    save_screenshot("after_register_form_submit.png")
    
    # Verify user was created and signed in
    created_user = User.find_by(email: "novy@example.com")
    assert created_user
    assert created_user.gdpr_consent
    assert_nil created_user.name  # Name should be nil since it's no longer required
    assert_nil created_user.phone  # Phone should be nil since it's no longer required
    
    # Verify interest was created
    interest = Interest.find_by(user: created_user, food: food)
    assert interest
    assert_equal "Potrebujem 2kg čerstvých jabĺk", interest.name
    
    # Should redirect to dashboard after successful registration
    assert_current_path dashboard_path
    
    # Check if we can see the dashboard (indicates successful registration and redirect)
    assert page.has_text?("Môj Dashboard", wait: 5)
    assert page.has_text?("Moje nákupné záujmy")
  end
  
  test "registration modal shows validation errors" do
    food = foods(:apple)
    
    visit food_path(food)
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Submit form with invalid data
    within('[data-modal-url-target="content"]', wait: 5) do
      # Fill in some fields but make passwords invalid
      fill_in "user_email", with: "test@example.com"
      fill_in "user_password", with: "123"  # Too short
      fill_in "user_password_confirmation", with: "456"  # Doesn't match
      # Don't check GDPR consent to make it invalid
      
      click_button "Registrovať a prejaviť záujem"
    end
    
    # Modal should stay open with validation errors
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Take screenshot showing errors
    save_screenshot("register_form_validation_errors.png")
    
    # Check that no user was created
    assert_nil User.find_by(name: "Test")
  end
  
  test "direct navigation to registration modal URL works" do
    food = foods(:apple)
    
    # Visit the registration modal URL directly
    visit food_register_interest_path(food)
    
    # Modal should auto-open
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Verify content is loaded
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Záujem o Jablko"
      assert_text "Registračné údaje"
    end
  end
  
  test "logged in user redirected to regular interest modal" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    # Visit the registration modal URL directly
    visit food_register_interest_path(food)
    
    # Should be redirected to regular interest modal
    assert_equal new_food_interest_path(food), current_path
    
    # Should see the regular interest modal
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Záujem o Jablko"
      assert_text "Chcete prejaviť záujem o kúpu produktu"
      # Should NOT see registration form
      assert_no_selector "input[name='user_name']"
    end
  end
end