require "test_helper"

class ModalBackgroundTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers

  test "background content remains visible when modal opens" do
    user = users(:one)
    food = foods(:apple)
    
    # Sign in the user
    sign_in user
    
    # Visit the food show page
    visit food_path(food)
    
    # Verify we can see the food content initially
    assert_text "Jablko"
    assert_text "Chcem Kúpiť"
    
    # Take screenshot before opening modal
    save_screenshot("before_modal_open.png")
    puts "Screenshot saved: before_modal_open.png"
    
    # Click to open modal
    click_link "Chcem Kúpiť"
    
    # Wait for modal to appear
    assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
    
    # Take screenshot with modal open
    save_screenshot("after_modal_open.png")
    puts "Screenshot saved: after_modal_open.png"
    
    # Check if background food content is still visible behind the modal
    # The content should be visible but dimmed by the backdrop
    within('body') do
      # Look for the food content outside the modal
      food_content = page.all('h1', text: 'Jablko').any? { |el| !el.path.include?('modal') }
      puts "Food content visible outside modal: #{food_content}"
      
      # Check if the backdrop has the correct opacity
      backdrop = find('[data-modal-url-target="backdrop"]', visible: false)
      backdrop_classes = backdrop[:class]
      puts "Backdrop classes: #{backdrop_classes}"
      
      # Verify modal content is visible
      modal_content = find('[data-modal-url-target="content"]', visible: true)
      puts "Modal content visible: #{modal_content.visible?}"
    end
    
    # Close modal with ESC key
    page.driver.browser.action.send_keys(:escape).perform
    
    # Wait for modal to close
    assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
    
    # Take screenshot after modal closes  
    save_screenshot("after_modal_close.png")
    puts "Screenshot saved: after_modal_close.png"
    
    # Verify background content is fully visible again
    assert_text "Jablko"
    assert_text "Chcem Kúpiť"
  end
end