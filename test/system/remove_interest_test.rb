require "test_helper"

class RemoveInterestTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers
  
  setup do
    @user = users(:one)
    @other_user = users(:two)
    @food = foods(:apple)
    
    # Use the existing interest from fixtures and update it
    @user_interest = interests(:one)
    @user_interest.update!(name: "Potrebujem 1kg jabĺk")
    
    # Create an interest for another user
    @other_interest = Interest.create!(
      user: @other_user,
      food: @food,
      name: "Chcem 2kg jabĺk"
    )
  end
  
  test "logged in user sees remove button for their own interest" do
    sign_in @user
    visit food_path(@food)
    
    # Verify both interests are displayed
    assert_text "Potrebujem 1kg jabĺk"
    assert_text "Chcem 2kg jabĺk"
    assert_text "Záujemcovia (2)"
    
    # Take screenshot of interest list
    save_screenshot("interest_list_with_remove_buttons.png")
    
    # Find the user's interest row and verify remove button exists
    within find('p.font-medium', text: @user.name).ancestor('div.flex.items-center.space-x-3') do
      assert_selector "button", text: "Odstrániť"
    end
    
    # Verify other user's interest doesn't have remove button
    within find('p.font-medium', text: @other_user.name).ancestor('div.flex.items-center.space-x-3') do
      assert_no_selector "button", text: "Odstrániť"
    end
  end
  
  test "clicking remove button opens confirmation modal" do
    sign_in @user
    visit food_path(@food)
    
    # Find and click the remove button for user's interest
    within find('p.font-medium', text: @user.name).ancestor('div.flex.items-center.space-x-3') do
      click_button "Odstrániť"
    end
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Verify modal URL
    assert_equal food_interest_path(@food, @user_interest), current_path
    
    # Take screenshot of confirmation modal
    save_screenshot("remove_interest_confirmation_modal.png")
    
    # Verify modal content
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Odstrániť záujem"
      assert_text "Naozaj chcete odstrániť svoj záujem o"
      assert_text @food.name
      assert_text "Potrebujem 1kg jabĺk"
    end
  end
  
  test "confirming removal deletes interest and closes modal" do
    sign_in @user
    visit food_path(@food)
    
    # Verify initial count
    assert_text "Záujemcovia (2)"
    
    # Click remove button
    within find('p.font-medium', text: @user.name).ancestor('div.flex.items-center.space-x-3') do
      click_button "Odstrániť"
    end
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Confirm removal
    within('[data-modal-url-target="content"]', wait: 5) do
      click_button "Odstrániť záujem"
    end
    
    # Take screenshot after removal
    save_screenshot("after_interest_removal.png")
    
    # Verify interest was removed from database
    assert_not Interest.exists?(@user_interest.id)
    
    # Verify other interest still exists
    assert Interest.exists?(@other_interest.id)
    
    # Verify count updated
    assert_text "Záujemcovia (1)"
    
    # Verify user's interest is no longer displayed
    assert_no_text "Potrebujem 1kg jabĺk"
    
    # Verify other user's interest is still displayed
    assert_text "Chcem 2kg jabĺk"
    
    # Verify modal is closed
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Verify URL is back to food page
    assert_equal food_path(@food), current_path
  end
  
  test "canceling removal closes modal without deleting interest" do
    sign_in @user
    visit food_path(@food)
    
    # Click remove button
    within find('p.font-medium', text: @user.name).ancestor('div.flex.items-center.space-x-3') do
      click_button "Odstrániť"
    end
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Cancel removal
    within('[data-modal-url-target="content"]', wait: 5) do
      click_button "Zrušiť"
    end
    
    # Verify interest still exists
    assert Interest.exists?(@user_interest.id)
    
    # Verify modal is closed
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Verify URL is back to food page
    assert_equal food_path(@food), current_path
    
    # Verify count unchanged
    assert_text "Záujemcovia (2)"
  end
  
  test "modal can be closed with ESC key" do
    sign_in @user
    visit food_path(@food)
    
    # Click remove button
    within find('p.font-medium', text: @user.name).ancestor('div.flex.items-center.space-x-3') do
      click_button "Odstrániť"
    end
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Press ESC key
    page.driver.browser.action.send_keys(:escape).perform
    
    # Verify modal is closed
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Verify interest still exists
    assert Interest.exists?(@user_interest.id)
  end
  
  test "logged out user does not see remove buttons" do
    visit food_path(@food)
    
    # Verify interests are displayed
    assert_text "Potrebujem 1kg jabĺk"
    assert_text "Chcem 2kg jabĺk"
    
    # Verify no remove buttons are present
    assert_no_selector "button", text: "Odstrániť"
  end
  
  test "direct navigation to remove interest modal URL works" do
    sign_in @user
    
    # Visit the remove interest modal URL directly
    visit food_interest_path(@food, @user_interest)
    
    # Modal should auto-open
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Verify content is loaded
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Odstrániť záujem"
      assert_text "Naozaj chcete odstrániť svoj záujem o"
    end
  end
  
  test "user cannot access remove modal for other user's interest" do
    sign_in @user
    
    # Try to visit remove modal for other user's interest
    visit food_interest_path(@food, @other_interest)
    
    # Should be redirected back to food page
    assert_equal food_path(@food), current_path
    
    # Should see error message
    assert_text "Nemáte oprávnenie na túto akciu"
  end
end