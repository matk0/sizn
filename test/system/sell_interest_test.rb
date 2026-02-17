require "test_helper"

class SellInterestTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers
  
  setup do
    @user = users(:one)
    @food = foods(:apple)
  end
  
  test "food show page displays 'Chcem Predať' button for logged-in users" do
    sign_in @user
    visit food_path(@food)
    
    # Verify both buttons are present
    assert_text "Chcem Kúpiť"
    assert_text "Chcem Predať"
    
    # Verify the "Chcem Predať" button exists and has proper styling
    sell_button = find_link("Chcem Predať")
    assert sell_button.present?
    
    # Take screenshot
    save_screenshot("sell_button_visible.png")
  end
  
  test "clicking 'Chcem Predať' opens sell interest modal" do
    sign_in @user
    visit food_path(@food)
    
    # Click the "Chcem Predať" button
    click_link "Chcem Predať"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Verify modal content is for selling
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Predaj #{@food.name}"
      assert_text "Chcete ponúknuť na predaj produkt"
    end
    
    # Take screenshot
    save_screenshot("sell_modal_open.png")
  end
  
  test "submitting sell interest form creates sell interest and redirects to food page" do
    sign_in @user
    visit food_path(@food)
    
    # Click the "Chcem Predať" button
    click_link "Chcem Predať"
    
    # Wait for modal to appear and have content
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    assert page.has_css?('[data-modal-url-target="content"]', visible: true, wait: 5)
    
    # Submit the form
    within('[data-modal-url-target="content"]', wait: 5) do
      click_button "Potvrdiť predaj"
    end
    
    # Wait for redirect
    sleep(1)
    
    # Verify we're back on food page
    assert_equal food_path(@food), current_path
    
    # Verify sell interest was created
    sell_interest = Interest.find_by(user: @user, food: @food, interest_type: :sell)
    assert sell_interest.present?
    assert_equal "Predaj #{@food.name} od #{@user.name}", sell_interest.name
    
    # Take screenshot
    save_screenshot("sell_interest_created.png")
  end
  
  test "food show page displays separate Predajcovia list" do
    # Create a sell interest
    sell_interest = Interest.create!(
      user: @user,
      food: @food,
      interest_type: :sell,
      name: "Predám 5kg jabĺk"
    )
    
    sign_in @user
    visit food_path(@food)
    
    # Verify separate sections exist
    assert_text "Záujemcovia"  # Buyers section
    assert_text "Predajcovia"  # Sellers section
    
    # Verify the sell interest appears in sellers section
    assert_text "Predám 5kg jabĺk"
    
    # Take screenshot
    save_screenshot("separate_lists_displayed.png")
  end
  
  test "food show page displays 'Chcem Predať' button for signed-out users" do
    visit food_path(@food)
    
    # Verify both buttons are present for signed-out users
    assert_text "Chcem Kúpiť"
    assert_text "Chcem Predať"
    
    # Verify the "Chcem Predať" button exists and has proper styling
    sell_button = find_link("Chcem Predať")
    assert sell_button[:class].include?("bg-green-600")
    
    # Click the sell button should open the registration modal
    sell_button.click
    
    # Wait for modal to appear and have content
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    assert page.has_css?('[data-modal-url-target="content"]', visible: true, wait: 5)
    
    # Verify modal contains registration form for sell interest
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Predaj"
      assert_text "Pre ponúknutie produktu na predaj sa musíte prihlásiť"
    end
  end

  test "signed-out user can register and create sell interest" do
    visit food_path(@food)
    
    # Click the "Chcem Predať" button
    click_link "Chcem Predať"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Fill in registration form
    within('[data-modal-url-target="content"]', wait: 5) do
      fill_in "user_email", with: "seller@example.com" 
      fill_in "user_password", with: "password123"
      fill_in "user_password_confirmation", with: "password123"
      check "user_gdpr_consent"
      fill_in "interest_name", with: "Predám 5kg bio jabĺk"
      
      # Submit the form
      click_button "Registrovať a ponúknuť predaj"
    end
    
    # Wait a bit for the form to process
    sleep 2
    
    # Check if we were redirected to dashboard (indicates success)
    assert_current_path dashboard_path
    
    # Check if we can see the dashboard
    assert page.has_text?("Môj Dashboard", wait: 5)
    
    # Verify the user was created and signed in with the new workflow
    created_user = User.find_by(email: "seller@example.com")
    assert created_user
    assert created_user.gdpr_consent
    assert_nil created_user.name  # Name should be nil since it's no longer required
    
    # Verify the sell interest was created in the database
    sell_interest = Interest.find_by(user: created_user, food: @food, interest_type: 'sell')
    assert sell_interest
    assert_equal "Predám 5kg bio jabĺk", sell_interest.name
    
    # Take screenshot
    save_screenshot("sell_interest_registration_complete.png")
  end

  test "user can remove their own sell interest" do
    # Create a sell interest
    sell_interest = Interest.create!(
      user: @user,
      food: @food,
      interest_type: :sell,
      name: "Predám 5kg jabĺk"
    )
    
    sign_in @user
    visit food_path(@food)
    
    # Find the sell interest in the sellers section and click remove
    within('main') do
      within('.bg-white.rounded-lg.shadow-sm.p-6', text: "Predajcovia") do
        within('div.flex.items-center.space-x-3', text: @user.name) do
          click_button "Odstrániť"
        end
      end
    end
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Confirm removal
    within('[data-modal-url-target="content"]', wait: 5) do
      click_button "Odstrániť záujem"
    end
    
    # Wait for redirect to complete by checking for success message
    assert page.has_content?('Váš záujem bol úspešne odstránený!', wait: 10)
    
    # Verify interest was removed
    assert_not Interest.exists?(sell_interest.id)
    
    # Take screenshot
    save_screenshot("sell_interest_removed.png")
  end
end