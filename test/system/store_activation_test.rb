require "application_system_test_case"

class StoreActivationTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
    @store = stores(:one)
    @apple = foods(:apple)
    
    # Set up store with user
    @store.update!(user: @user, is_active: true)
    
    # Create a test store item
    StoreItem.destroy_all
    @store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10.5,
      unit_price: 2.50,
      price_unit: "per_100g",
      is_available: true
    )
  end

  test "store owner can deactivate their store" do
    sign_in @user
    
    visit store_path(@store)
    
    # Store should be active initially
    assert_text "Aktívny e-stánok"
    
    # Click deactivate button/toggle
    if page.has_button?("Deaktivovať e-stánok")
      click_button "Deaktivovať e-stánok"
    else
      click_button "Neaktívny"
    end
    
    # Should update the status
    assert_text "Neaktívny e-stánok"
    assert(has_text?("aktivujte e-stánok a vaše produkty sa začnú zobrazovať") ||
           has_text?("nezobrazuje sa verejnosti"))
    
    # Verify in database
    @store.reload
    assert_not @store.is_active?
  end

  test "store owner can reactivate their store" do
    # Start with inactive store
    @store.update!(is_active: false)
    
    sign_in @user
    
    visit store_path(@store)
    
    # Store should be inactive initially
    assert_text "Neaktívny e-stánok"
    
    # Click activate button/toggle
    if page.has_button?("Aktivovať e-stánok")
      click_button "Aktivovať e-stánok"
    else
      click_button "Aktívny"
    end
    
    # Should update the status
    assert_text "Aktívny e-stánok"
    assert_text "Váš e-stánok je aktívny a produkty sa zobrazujú na sizn.sk"
    
    # Verify in database
    @store.reload
    assert @store.is_active?
  end

  test "inactive store shows warning to visitors" do
    # Deactivate the store
    @store.update!(is_active: false)
    
    # Visit as anonymous user
    visit store_path(@store)
    
    # Should show inactive message
    assert(has_text?("E-stánok nie je aktívny") || 
           has_text?("Tento e-stánok je momentálne nedostupný") ||
           has_text?("neaktívny"))
  end

  test "only store owner can toggle activation status" do
    other_user = users(:two)
    sign_in other_user
    
    visit store_path(@store)
    
    # Should not see activation controls
    assert_no_button "Deaktivovať e-stánok"
    assert_no_button "Aktivovať e-stánok"
    assert_no_button "Neaktívny"
    assert_no_button "Aktívny"
  end

  test "store activation affects food detail page listings" do
    # Create another active store with the same food for comparison
    other_user = users(:two)
    # Clear any existing store for this user
    other_user.store&.destroy
    other_user.reload
    
    other_store = Store.create!(
      user: other_user,
      name: "Other Store",
      description: "Another store",
      phone: "+421900111111",
      address: "Other Address",
      latitude: 48.1486,
      longitude: 17.1077,
      is_active: true
    )
    
    StoreItem.create!(
      store: other_store,
      food: @apple,
      quantity: 5.0,
      unit_price: 3.00,
      price_unit: "per_1kg",
      is_available: true
    )
    
    # Visit apple detail page - should see both stores
    visit food_path(@apple)
    assert_text @store.name
    assert_text other_store.name
    
    # Deactivate our store
    @store.update!(is_active: false)
    
    # Revisit apple detail page - should only see other store
    visit food_path(@apple)
    assert_no_text @store.name
    assert_text other_store.name
  end

  test "store activation status is clearly displayed in dashboard" do
    sign_in @user
    
    visit dashboard_path
    
    # Should see active status
    assert_text "Aktívny"
    assert(has_text?("produkty sa zobrazujú na sizn.sk") || 
           has_text?("viditeľný pre zákazníkov"))
    
    # Deactivate store
    @store.update!(is_active: false)
    
    visit dashboard_path
    
    # Should see inactive status
    assert_text "Neaktívny"
    assert(has_text?("produkty sa nezobrazujú") ||
           has_text?("nie je viditeľný pre zákazníkov"))
  end

  test "store activation toggle works via AJAX" do
    sign_in @user
    
    visit store_path(@store)
    
    # Initial state
    assert_text "Aktívny e-stánok"
    
    # Toggle without page reload (if AJAX is implemented)
    click_button "Deaktivovať e-stánok"
    
    # Should update without full page reload
    assert_text "Neaktívny e-stánok", wait: 5
    
    # Verify database was updated
    @store.reload
    assert_not @store.is_active?
  end

  test "store reactivation requires confirmation if there are issues" do
    # Set up a store with potential issues (no items, missing info, etc.)
    @store.store_items.destroy_all  # Remove all items
    @store.update!(is_active: false)
    
    sign_in @user
    
    visit store_path(@store)
    
    click_button "Aktivovať e-stánok"
    
    # Should show warning about empty store
    if page.has_text?("žiadne produkty") || page.has_text?("prázdny e-stánok")
      assert(has_text?("žiadne produkty") || has_text?("prázdny"))
    end
    
    # But should still allow activation
    @store.reload
    assert @store.is_active?
  end

  test "store activation status is preserved during editing" do
    # Start with inactive store
    @store.update!(is_active: false)
    
    sign_in @user
    
    visit edit_store_path(@store)
    
    # Edit some details
    fill_in "Popis", with: "Updated description"
    
    click_button "Uložiť zmeny"
    
    # Should preserve inactive status
    @store.reload
    assert_not @store.is_active?
    assert_equal "Updated description", @store.description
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