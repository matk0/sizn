require "application_system_test_case"

class PlacesAutocompleteTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers
  
  setup do
    # Mock Google Maps API key
    Rails.application.config.google_places_api_key = "test_api_key"
    @user = users(:one)
    
    # Since PlaceAutocompleteElement might not be available in test environment,
    # we'll test with the legacy API for now
    @use_legacy_api = true
  end

  test "places autocomplete controller initializes with correct configuration" do
    sign_in @user
    visit edit_profile_path
    
    # Check that the controller is properly initialized
    assert_selector "[data-controller='places-autocomplete']"
    assert_selector "[data-places-autocomplete-api-key-value='test_api_key']"
    assert_selector "[data-places-autocomplete-country-value='sk']"
    assert_selector "[data-places-autocomplete-language-value='sk']"
    
    # Check that targets are present (note: the input has multiple targets)
    assert_selector "[data-places-autocomplete-target~='input']"
    assert_selector "[data-places-autocomplete-target='latitude']", visible: :hidden
    assert_selector "[data-places-autocomplete-target='longitude']", visible: :hidden
  end

  test "user can update location in profile" do
    user = users(:one)
    sign_in user
    
    visit edit_profile_path

    # Clear and fill the address field with a different city
    fill_in "Mesto/Obec", with: ""
    fill_in "Mesto/Obec", with: "Trnava"
    
    # Simulate autocomplete selection by directly setting all field values
    # This simulates what would happen when a user selects from the autocomplete dropdown
    page.execute_script("document.querySelector('#user_address').value = 'Trnava'")
    page.execute_script("document.querySelector('#user_latitude').value = '48.3774'")
    page.execute_script("document.querySelector('#user_longitude').value = '17.5885'")
    
    click_button "Uložiť zmeny"
    
    # Wait for redirect to profile page
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný."
    
    # Verify the location was updated
    user.reload
    assert_equal "Trnava", user.address
    assert_equal 48.3774, user.latitude
    assert_equal 17.5885, user.longitude
  end

  test "travel radius is preserved when updating location" do
    user = users(:one)
    user.update!(travel_radius: 75)
    sign_in user
    
    visit edit_profile_path
    
    # Verify travel radius is displayed
    assert_field "Maximálna vzdialenosť", with: "75"
    
    fill_in "Mesto/Obec", with: ""
    fill_in "Mesto/Obec", with: "Prešov"
    
    # Simulate autocomplete selection by setting all field values
    page.execute_script("document.querySelector('[data-places-autocomplete-target~=\"input\"]').value = 'Prešov'")
    page.execute_script("document.querySelector('[data-places-autocomplete-target=\"latitude\"]').value = '49.0018'")
    page.execute_script("document.querySelector('[data-places-autocomplete-target=\"longitude\"]').value = '21.2393'")
    
    click_button "Uložiť zmeny"
    
    # Wait for redirect to profile page
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný."
    
    user.reload
    assert_equal 75, user.travel_radius
    assert_equal "Prešov", user.address
  end

  test "address field value is properly submitted when user types manually" do
    user = users(:one)
    sign_in user
    
    visit edit_profile_path
    
    # Start with a clean address
    user.update!(address: nil, latitude: nil, longitude: nil)
    visit edit_profile_path
    
    # User manually types a city name without using autocomplete
    fill_in "Mesto/Obec", with: "Trnava"
    
    click_button "Uložiť zmeny"
    
    # Wait for redirect to profile page
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný."
    
    # Verify the manually typed address was saved
    user.reload
    assert_equal "Trnava", user.address, "Manually typed address should be saved"
  end

  test "address field validation error with short input" do
    user = users(:one)
    sign_in user
    
    visit edit_profile_path
    
    # Try to enter an address that's too short (less than 5 characters)
    fill_in "Mesto/Obec", with: "xy"  # Only 2 characters
    
    click_button "Uložiť zmeny"
    
    # Should stay on edit page due to validation error
    assert_current_path edit_profile_path
    
    # Should show validation error
    assert_text "Address is too short"
  end

  test "address field saves correctly when Google Places controller is active" do
    user = users(:one)
    sign_in user
    
    visit edit_profile_path
    
    # Start with existing address
    user.update!(address: "Bratislava", latitude: 48.1486, longitude: 17.1077)
    visit edit_profile_path
    
    # Check initial value is displayed
    assert_field "Mesto/Obec", with: "Bratislava"
    
    # Wait for Google Places to potentially initialize and hide the original input
    sleep 0.5
    
    # Check if the original input is hidden (Google Places replaced it)
    original_input_hidden = page.evaluate_script(
      "const input = document.querySelector('#user_address'); " +
      "!!(input && input.style.display === 'none');"
    )
    
    if original_input_hidden
      puts "Google Places has hidden the original input"
      # If Places controller is active, we need to interact with both inputs
      # Set value in both the visible autocomplete element AND the hidden original
      page.execute_script(
        "var originalInput = document.querySelector('#user_address'); " +
        "if (originalInput) { originalInput.value = 'Trnava'; } " +
        "var placeElement = document.querySelector('gmp-place-autocomplete'); " +
        "if (placeElement) { " +
          "var innerInput = placeElement.querySelector('input'); " +
          "if (innerInput) { innerInput.value = 'Trnava'; } " +
        "}"
      )
    else
      puts "Using standard input field"
      # Standard case - just fill the input
      fill_in "Mesto/Obec", with: ""
      fill_in "Mesto/Obec", with: "Trnava"
    end
    
    # Debug: Check what value is actually in the input before submission
    input_value = page.evaluate_script("document.querySelector('#user_address').value")
    puts "Hidden input field value before submission: '#{input_value}'"
    
    click_button "Uložiť zmeny"
    
    # Wait for redirect to profile page
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný."
    
    # Debug: Check what was actually saved to the database
    user.reload
    puts "User address in database: '#{user.address}'"
    puts "User address present?: #{user.address.present?}"
    
    # Check that profile page shows the new address instead of "Nezadané"
    assert page.has_text?("Trnava"), "Profile should show the saved address 'Trnava'"
    assert_not page.has_text?("Nezadané"), "Profile should not show 'Nezadané' for address"
    
    # Now the address should be correctly saved
    assert_equal "Trnava", user.address, "New address should be saved correctly"
  end
end