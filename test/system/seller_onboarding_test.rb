require "application_system_test_case"

class SellerOnboardingTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
    @non_seller = users(:two)
    @apple = foods(:apple)
    @carrot = foods(:carrot)
    
    # Ensure clean state - destroy all stores and related data
    Store.destroy_all
    StoreItem.destroy_all
    
    # Ensure users don't have any cached store association
    @user.reload
    @non_seller.reload
  end

  test "non-seller user sees seller onboarding section in dashboard" do
    sign_in @non_seller
    
    visit dashboard_path
    
    # Should see onboarding section for non-sellers
    assert_selector "h2", text: "Začnite predávať!"
    assert_text "Máte vlastnú úrodu, záhradu alebo farmu?"
    assert_text "Vytvorte si e-stánok a začnite predávať svoje produkty"
    
    # Should see onboarding button
    assert_selector "a[href='#{new_store_path}']", text: "Vytvoriť e-stánok"
  end

  test "seller user does not see onboarding section" do
    # Create a store for the user first
    store = Store.create!(
      user: @user,
      name: "Test Store",
      description: "Test description",
      phone: "+421900123456",
      address: "Test Address 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077
    )
    
    sign_in @user
    
    visit dashboard_path
    
    # Should not see onboarding section
    assert_no_text "Začnite predávať!"
    assert_no_text "Vytvoriť e-stánok"
    
    # Should see store management section instead
    assert_selector "h2", text: "Môj e-stánok: #{store.name}"
  end

  test "complete seller onboarding flow from dashboard to success" do
    # Ensure clean state - explicitly check that user has no store
    assert_nil @non_seller.reload.store, "Non-seller should not have a store initially"
    
    sign_in @non_seller
    
    # Start from dashboard
    visit dashboard_path
    
    # Wait for page to load and verify onboarding section is present
    assert_selector "h2", text: "Začnite predávať!", wait: 10
    
    # Click onboarding button
    click_link "Vytvoriť e-stánok"
    
    assert_current_path new_store_path
    assert_selector "h1", text: "Vytvoriť e-stánok"
    
    # Fill in store details using JavaScript to avoid any interference
    page.execute_script(<<~JS)
      document.getElementById('store_name').value = 'Bio Farma Nováková';
      document.getElementById('store_description').value = 'Rodinná bio farma s čerstvým ovocím a zeleninou z vlastného pestovania';
      document.getElementById('store_phone').value = '+421905123456';
      document.getElementById('store_address').value = 'Hlavná 123, Trnava';
    JS
    
    # Set coordinates manually using more direct approach (find all matching fields)
    page.execute_script(<<~JS)
      // Set all latitude fields
      document.querySelectorAll('input[name="store[latitude]"]').forEach(function(field) {
        field.value = '48.3774';
      });
      // Set all longitude fields  
      document.querySelectorAll('input[name="store[longitude]"]').forEach(function(field) {
        field.value = '17.5880';
      });
    JS
    
    # Submit form
    click_button "Vytvoriť e-stánok"
    
    # Should redirect to success page
    store = Store.find_by(user: @non_seller)
    assert_not_nil store
    assert_current_path success_store_path(store)
    
    # Verify success page content
    assert_selector "h1", text: "Gratulujeme! 🎉"
    assert_text "Váš e-stánok Bio Farma Nováková bol úspešne vytvorený!"
    
    # Should show next steps
    assert_text "Ďalšie kroky"
    assert_selector "a[href='#{new_store_store_item_path(store)}']", text: "Pridať produkt"
    assert_selector "a[href='#{store_path(store)}']", text: "Zobraziť e-stánok"
    assert_selector "a[href='#{dashboard_path}']", text: "Ísť na dashboard"
    
    # Verify store was created with correct attributes
    assert_equal "Bio Farma Nováková", store.name
    assert_equal "Rodinná bio farma s čerstvým ovocím a zeleninou z vlastného pestovania", store.description
    assert_equal "+421905123456", store.phone
    assert_equal "Hlavná 123, Trnava", store.address
    assert_equal 48.3774, store.latitude.to_f
    assert_equal 17.5880, store.longitude.to_f
    assert store.is_active? # Should be active by default
  end

  test "store creation fails with invalid data" do
    sign_in @non_seller
    
    visit new_store_path
    
    # Submit form without required fields
    click_button "Vytvoriť e-stánok"
    
    # Should stay on form page with errors
    assert_current_path new_store_path # Should stay on new_store_path on validation failure
    
    # Verify no store was created
    assert_nil Store.find_by(user: @non_seller)
  end

  test "store creation requires authentication" do
    visit new_store_path
    
    # Should redirect to login
    assert_current_path new_user_session_path
  end

  test "user cannot create multiple stores" do
    # Create first store
    Store.create!(
      user: @non_seller,
      name: "First Store",
      description: "First description",
      phone: "+421900111111",
      address: "First Address",
      latitude: 48.1486,
      longitude: 17.1077
    )
    
    sign_in @non_seller
    
    visit new_store_path
    
    # Should redirect to existing store
    store = Store.find_by(user: @non_seller)
    assert_current_path store_path(store)
    assert_text "Už máte vytvorený e-stánok"
  end

  test "success page allows navigation to key actions" do
    # Create a store first
    store = Store.create!(
      user: @non_seller,
      name: "Test Store",
      description: "Test description",
      phone: "+421900123456",
      address: "Test Address",
      latitude: 48.1486,
      longitude: 17.1077
    )
    
    sign_in @non_seller
    
    visit success_store_path(store)
    
    # Test navigation to add first product
    click_link "Pridať produkt"
    assert_current_path new_store_store_item_path(store)
    
    # Go back and test navigation to store view
    visit success_store_path(store)
    click_link "Zobraziť e-stánok"
    assert_current_path store_path(store)
    
    # Go back and test navigation to dashboard
    visit success_store_path(store)
    click_link "Ísť na dashboard"
    assert_current_path dashboard_path
  end

  test "success page shows store information summary" do
    store = Store.create!(
      user: @non_seller,
      name: "Bio Farm Test",
      description: "Organic vegetables and fruits",
      phone: "+421900123456",
      address: "Farm Road 123, Countryside",
      latitude: 48.1486,
      longitude: 17.1077
    )
    
    sign_in @non_seller
    
    visit success_store_path(store)
    
    # Should show store details
    assert_text "Bio Farm Test"
    assert_text "Organic vegetables and fruits"
    assert_text "Farm Road 123, Countryside"
    assert_text "Aktívny e-stánok" # Store should be active by default
  end

  private

  def sign_in(user)
    # Set password directly on user for system tests
    user.update!(password: "password123", password_confirmation: "password123")
    
    visit new_user_session_path
    
    # Dismiss cookie banner that might interfere with the form
    dismiss_cookie_banner
    
    # Wait for the form to be fully loaded and visible
    assert_selector "form", wait: 10
    
    # Use JavaScript to set form values to avoid conflicts with other JS
    page.execute_script(<<~JS)
      document.getElementById('user_email').value = '#{user.email}';
      document.getElementById('user_password').value = 'password123';
    JS
    
    click_button "Prihlásiť"
    
    # Wait for redirect to complete and verify user is signed in
    assert_text user.name, wait: 10
  end
end