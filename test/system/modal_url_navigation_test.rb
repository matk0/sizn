require "test_helper"

class ModalUrlNavigationTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers

  test "modal URLs are navigatable and shareable" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    # Visit the food show page
    visit food_path(food)
    
    # Verify initial URL
    assert_equal food_path(food), current_path
    
    # Click to open modal
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear and URL to change
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    assert_equal new_food_interest_path(food), current_path
    
    # The modal URL should be shareable - copy current URL
    modal_url = current_url
    puts "Modal URL: #{modal_url}"
    
    # Close modal to go back to original page
    within('[data-modal-url-target="dialog"]') do
      click_button "Zavrieť"
    end
    
    # Verify we're back to original URL
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    assert_equal food_path(food), current_path
    
    # Now test direct navigation to modal URL
    visit modal_url
    
    # Modal should auto-open when visiting the modal URL directly
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    assert_equal new_food_interest_path(food), current_path
    
    # Verify modal content is loaded
    within('[data-modal-url-target="content"]', wait: 5) do
      assert_text "Záujem o Jablko"
    end
  end
  
  test "browser back button closes modal and restores URL" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    # Visit the food show page
    visit food_path(food)
    original_url = current_url
    
    # Open modal
    click_link "Chcem Kúpiť"
    
    # Verify modal is open and URL changed
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    assert_equal new_food_interest_path(food), current_path
    
    # Use browser back button
    page.go_back
    
    # Modal should close and URL should be restored
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    assert_equal food_path(food), current_path
  end
  
  test "browser forward button reopens modal" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    # Visit the food show page
    visit food_path(food)
    
    # Open modal
    click_link "Chcem Kúpiť"
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Go back (closes modal)
    page.go_back
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Go forward (should reopen modal)
    page.go_forward
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    assert_equal new_food_interest_path(food), current_path
  end
end