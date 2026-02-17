require "application_system_test_case"

class StoreItemManagementTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
    @store = stores(:one)
    @apple = foods(:apple)
    @carrot = foods(:carrot)
    
    # Ensure user has a store
    @store.update!(user: @user)
    
    # Clean up any existing store items
    StoreItem.destroy_all
  end

  test "seller can add new store item" do
    sign_in @user
    
    visit store_path(@store)
    
    # Click "Add Product" button
    click_link "Pridať produkt"
    
    assert_current_path new_store_store_item_path(@store)
    assert_selector "h1", text: "Pridať produkt"
    
    # Fill in store item details using JavaScript
    page.execute_script(<<~JS)
      document.getElementById('store_item_food_id').value = '#{@apple.id}';
      document.getElementById('store_item_quantity').value = '10.5';
      document.getElementById('store_item_unit_price').value = '2.50';
      document.querySelector('input[name="store_item[price_unit]"][value="0"]').checked = true; // per_100g
    JS
    
    # Submit form
    click_button "Pridať produkt"
    
    # Should redirect to store page and show new item
    assert_current_path store_path(@store)
    assert_text "Produkt bol úspešne pridaný"
    
    # Verify item was created
    store_item = StoreItem.find_by(store: @store, food: @apple)
    assert_not_nil store_item
    assert_equal 10.5, store_item.quantity
    assert_equal 2.50, store_item.unit_price
    assert_equal "per_100g", store_item.price_unit
    assert store_item.is_available?
    
    # Verify item appears on store page
    assert_text @apple.name
    assert_text "2.5€/100g"
  end

  test "seller can edit existing store item" do
    # Create a store item first
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 5.0,
      unit_price: 3.00,
      price_unit: "per_1kg",
      is_available: true
    )
    
    sign_in @user
    
    visit store_path(@store)
    
    # Click edit button for the store item
    within("[data-store-item-id='#{store_item.id}']") do
      click_link "Upraviť"
    end
    
    assert_current_path edit_store_store_item_path(@store, store_item)
    
    # Update the item details
    page.execute_script(<<~JS)
      document.getElementById('store_item_quantity').value = '15.0';
      document.getElementById('store_item_unit_price').value = '3.50';
      document.querySelector('input[name="store_item[price_unit]"][value="0"]').checked = true; // change to per_100g
    JS
    
    click_button "Uložiť zmeny"
    
    # Should redirect to store page
    assert_current_path store_path(@store)
    assert_text "Produkt bol úspešne aktualizovaný"
    
    # Verify changes
    store_item.reload
    assert_equal 15.0, store_item.quantity
    assert_equal 3.50, store_item.unit_price
    assert_equal "per_100g", store_item.price_unit
  end

  test "seller can delete store item" do
    # Create a store item first
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 5.0,
      unit_price: 3.00,
      price_unit: "per_1kg",
      is_available: true
    )
    
    sign_in @user
    
    visit store_path(@store)
    
    # Should see the store item
    assert_text @apple.name
    
    # Click delete button
    within("[data-store-item-id='#{store_item.id}']") do
      accept_confirm do
        click_link "Odstrániť"
      end
    end
    
    # Should redirect to store page and item should be gone
    assert_current_path store_path(@store)
    assert_text "Produkt bol úspešne odstránený"
    assert_no_text @apple.name
    
    # Verify item was deleted
    assert_nil StoreItem.find_by(id: store_item.id)
  end

  test "seller can toggle store item availability" do
    # Create a store item first
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 5.0,
      unit_price: 3.00,
      price_unit: "per_1kg",
      is_available: true
    )
    
    sign_in @user
    
    visit store_path(@store)
    
    # Should show as available
    within("[data-store-item-id='#{store_item.id}']") do
      assert_text "Dostupné"
    end
    
    # Toggle availability
    within("[data-store-item-id='#{store_item.id}']") do
      click_button "Označiť ako nedostupné"
    end
    
    # Should now show as unavailable
    within("[data-store-item-id='#{store_item.id}']") do
      assert_text "Nedostupné"
    end
    
    # Verify in database
    store_item.reload
    assert_not store_item.is_available?
  end

  test "store item creation requires valid data" do
    sign_in @user
    
    visit new_store_store_item_path(@store)
    
    # Submit form without filling required fields
    click_button "Pridať produkt"
    
    # Should stay on form page with errors
    assert_current_path store_store_items_path(@store)
    
    # Verify no item was created
    assert_equal 0, StoreItem.where(store: @store).count
  end

  test "only store owner can manage store items" do
    other_user = users(:two)
    sign_in other_user
    
    # Try to access new store item page
    visit new_store_store_item_path(@store)
    
    # Should be redirected (authorization failure)
    assert_not_equal new_store_store_item_path(@store), current_path
  end

  test "store item shows correct pricing format" do
    # Create items with different pricing units
    item_per_100g = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 5.0,
      unit_price: 2.50,
      price_unit: "per_100g",
      is_available: true
    )
    
    item_per_1kg = StoreItem.create!(
      store: @store,
      food: @carrot,
      quantity: 10.0,
      unit_price: 8.00,
      price_unit: "per_1kg",
      is_available: true
    )
    
    sign_in @user
    
    visit store_path(@store)
    
    # Verify correct pricing display
    assert_text "2.5€/100g"
    assert_text "8€/1kg"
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