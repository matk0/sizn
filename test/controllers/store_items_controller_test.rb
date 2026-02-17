require "test_helper"

class StoreItemsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @other_user = users(:two)
    @store = stores(:one)  # belongs to @user
    @other_store = stores(:two)  # belongs to @other_user
    @apple = foods(:apple)
    @carrot = foods(:carrot)
    
    # Clear existing store items to avoid uniqueness conflicts
    @store.store_items.destroy_all
    @other_store.store_items.destroy_all
    
    # Create a test store item
    @store_item = @store.store_items.create!(
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g",
      is_available: true
    )
  end

  # Authentication tests
  test "should redirect to login when not authenticated" do
    get store_store_items_path(@store)
    assert_redirected_to new_user_session_path

    get new_store_store_item_path(@store)
    assert_redirected_to new_user_session_path

    post store_store_items_path(@store), params: { store_item: { food_id: @carrot.id } }
    assert_redirected_to new_user_session_path
  end

  # Authorization tests - store ownership
  test "should deny access to non-store-owner" do
    sign_in @other_user

    get store_store_items_path(@store)
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]

    get new_store_store_item_path(@store)
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]

    post store_store_items_path(@store), params: { store_item: { food_id: @carrot.id } }
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]
  end

  # Index action tests
  test "should show store items index for store owner" do
    sign_in @user
    get store_store_items_path(@store)
    
    assert_response :success
    assert_match @store.name, response.body
    assert_match @apple.name, response.body
  end

  test "should categorize items by fruits and vegetables in index" do
    # Add a vegetable item
    @store.store_items.create!(
      food: @carrot,
      quantity: 5,
      unit_price: 8.00,
      price_unit: "per_1kg",
      is_available: true
    )
    
    sign_in @user
    get store_store_items_path(@store)
    
    assert_response :success
    # Both fruits and vegetables should be displayed
    assert_match @apple.name, response.body
    assert_match @carrot.name, response.body
  end

  test "should show empty state when no items" do
    @store.store_items.destroy_all
    
    sign_in @user
    get store_store_items_path(@store)
    
    assert_response :success
    # Check for empty state message or placeholder
    assert_match /žiadne|pridajte|prázdny/i, response.body
  end

  # Note: Show action is not available (routes config: except: [:show])
  # Store items are managed through the index view

  # New action tests
  test "should show new store item form for store owner" do
    sign_in @user
    get new_store_store_item_path(@store)
    
    assert_response :success
    assert_select "form[action=?]", store_store_items_path(@store)
    assert_select "select[name='store_item[food_id]']"
    assert_select "input[name='store_item[quantity]']"
    assert_select "input[name='store_item[unit_price]']"
    assert_select "input[name='store_item[price_unit]'][type='radio']"
  end

  test "should only show available foods in new form" do
    sign_in @user
    get new_store_store_item_path(@store)
    
    assert_response :success
    # @carrot should be available (not in store yet)
    assert_match @carrot.name, response.body
    # @apple might not be available (already in store) - depends on form logic
  end

  test "should not show new form for non-owner" do
    sign_in @other_user
    get new_store_store_item_path(@store)
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]
  end

  # Create action tests
  test "should create store item with valid parameters" do
    sign_in @user
    
    assert_difference('@store.store_items.count') do
      post store_store_items_path(@store), params: {
        store_item: {
          food_id: @carrot.id,
          quantity: 15.5,
          unit_price: 3.75,
          price_unit: "per_100g",
          is_available: true
        }
      }
    end
    
    assert_redirected_to store_store_items_path(@store)
    assert_match "#{@carrot.name} bol pridaný do ponuky", flash[:notice]
    
    new_item = @store.store_items.find_by(food: @carrot)
    assert_not_nil new_item
    assert_equal @carrot, new_item.food
    assert_equal 15.5, new_item.quantity
    assert_equal 3.75, new_item.unit_price
    assert new_item.per_100g?
    assert new_item.is_available?
  end

  test "should not create store item with invalid parameters" do
    sign_in @user
    
    assert_no_difference('@store.store_items.count') do
      post store_store_items_path(@store), params: {
        store_item: {
          food_id: @carrot.id,
          quantity: "",  # Invalid: blank quantity
          unit_price: 3.75,
          price_unit: "per_100g"
        }
      }
    end
    
    assert_response :unprocessable_entity
    # Check for error in form (different error display in this form)
    assert_match "Chyby vo formulári", response.body
  end

  test "should not create duplicate food items in same store" do
    sign_in @user
    
    # Try to add the same food (@apple) again
    assert_no_difference('@store.store_items.count') do
      post store_store_items_path(@store), params: {
        store_item: {
          food_id: @apple.id,  # Already exists in store
          quantity: 5,
          unit_price: 2.00,
          price_unit: "per_100g"
        }
      }
    end
    
    assert_response :unprocessable_entity
    assert_match "Chyby vo formulári", response.body
  end

  test "should not create store item for non-owner" do
    sign_in @other_user
    
    assert_no_difference('StoreItem.count') do
      post store_store_items_path(@store), params: {
        store_item: {
          food_id: @carrot.id,
          quantity: 10,
          unit_price: 2.50,
          price_unit: "per_100g"
        }
      }
    end
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]
  end

  # Edit action tests
  test "should show edit form for store owner" do
    sign_in @user
    get edit_store_store_item_path(@store, @store_item)
    
    assert_response :success
    assert_select "form[action=?]", store_store_item_path(@store, @store_item)
    assert_select "input[value='#{@store_item.quantity}']"
    assert_select "input[value='#{@store_item.unit_price}']"
  end

  test "should not show edit form for non-owner" do
    sign_in @other_user
    get edit_store_store_item_path(@store, @store_item)
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]
  end

  # Update action tests
  test "should update store item with valid parameters" do
    sign_in @user
    
    patch store_store_item_path(@store, @store_item), params: {
      store_item: {
        quantity: 20.0,
        unit_price: 3.00,
        price_unit: "per_1kg",
        is_available: false
      }
    }
    
    assert_redirected_to store_store_items_path(@store)
    assert_match "#{@apple.name} bol aktualizovaný", flash[:notice]
    
    @store_item.reload
    assert_equal 20.0, @store_item.quantity
    assert_equal 3.00, @store_item.unit_price
    assert @store_item.per_1kg?
    assert_not @store_item.is_available?
  end

  test "should not update store item with invalid parameters" do
    sign_in @user
    original_quantity = @store_item.quantity
    
    patch store_store_item_path(@store, @store_item), params: {
      store_item: {
        quantity: -5,  # Invalid: negative quantity
        unit_price: 3.00
      }
    }
    
    assert_response :unprocessable_entity
    assert_match "Chyby vo formulári", response.body
    
    @store_item.reload
    assert_equal original_quantity, @store_item.quantity
  end

  test "should not update store item for non-owner" do
    sign_in @other_user
    original_quantity = @store_item.quantity
    
    patch store_store_item_path(@store, @store_item), params: {
      store_item: {
        quantity: 50.0
      }
    }
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]
    
    @store_item.reload
    assert_equal original_quantity, @store_item.quantity
  end

  # Destroy action tests
  test "should delete store item for owner" do
    sign_in @user
    food_name = @store_item.food.name
    
    assert_difference('@store.store_items.count', -1) do
      delete store_store_item_path(@store, @store_item)
    end
    
    assert_redirected_to store_store_items_path(@store)
    assert_match "#{food_name} bol odstránený z ponuky", flash[:notice]
  end

  test "should not delete store item for non-owner" do
    sign_in @other_user
    
    assert_no_difference('@store.store_items.count') do
      delete store_store_item_path(@store, @store_item)
    end
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie spravovať túto predajňu.', flash[:alert]
  end

  # Parameter filtering tests
  test "should only permit allowed store item parameters" do
    sign_in @user
    original_store_id = @store_item.store_id
    original_created_at = @store_item.created_at
    
    patch store_store_item_path(@store, @store_item), params: {
      store_item: {
        quantity: 25.0,
        food_id: @carrot.id,         # This is allowed in the controller
        store_id: @other_store.id,   # Should be filtered out
        created_at: 1.day.ago        # Should be filtered out
      }
    }
    
    @store_item.reload
    assert_equal 25.0, @store_item.quantity
    assert_equal @carrot, @store_item.food  # food_id is permitted, so this changes
    assert_equal original_store_id, @store_item.store_id  # This should not change
    assert_equal original_created_at.to_i, @store_item.created_at.to_i  # This should not change
  end

  # Nested resource routing tests
  test "should use correct nested routes" do
    assert_routing(
      { path: "/stores/1/store_items", method: :get },
      { controller: "store_items", action: "index", store_id: "1" }
    )
    assert_routing(
      { path: "/stores/1/store_items/new", method: :get },
      { controller: "store_items", action: "new", store_id: "1" }
    )
    assert_routing(
      { path: "/stores/1/store_items", method: :post },
      { controller: "store_items", action: "create", store_id: "1" }
    )
    assert_routing(
      { path: "/stores/1/store_items/1/edit", method: :get },
      { controller: "store_items", action: "edit", store_id: "1", id: "1" }
    )
    assert_routing(
      { path: "/stores/1/store_items/1", method: :patch },
      { controller: "store_items", action: "update", store_id: "1", id: "1" }
    )
    assert_routing(
      { path: "/stores/1/store_items/1", method: :delete },
      { controller: "store_items", action: "destroy", store_id: "1", id: "1" }
    )
  end

  # Error handling tests
  test "should handle non-existent store" do
    sign_in @user
    
    get store_store_items_path(store_id: 99999)
    assert_response :not_found
  end

  test "should handle non-existent store item" do
    sign_in @user
    
    get edit_store_store_item_path(@store, id: 99999)
    assert_response :not_found
  end

  test "should handle store item from different store" do
    # Create item in other store
    other_item = @other_store.store_items.create!(
      food: @carrot,
      quantity: 5,
      unit_price: 2.00,
      price_unit: "per_100g"
    )
    
    sign_in @user
    
    # Try to access other store's item through current store
    get edit_store_store_item_path(@store, other_item)
    assert_response :not_found
  end

  # Business logic tests
  test "should handle different price units" do
    sign_in @user
    
    # Test per_100g
    post store_store_items_path(@store), params: {
      store_item: {
        food_id: @carrot.id,
        quantity: 10,
        unit_price: 2.50,
        price_unit: "per_100g"
      }
    }
    
    item = @store.store_items.last
    assert item.per_100g?
    assert_equal "per_100g", item.price_unit
    
    # Update to per_1kg
    patch store_store_item_path(@store, item), params: {
      store_item: {
        price_unit: "per_1kg",
        unit_price: 25.0
      }
    }
    
    item.reload
    assert item.per_1kg?
    assert_equal 25.0, item.unit_price
  end

  test "should handle availability toggle" do
    sign_in @user
    
    # Item starts as available
    assert @store_item.is_available?
    
    # Make unavailable
    patch store_store_item_path(@store, @store_item), params: {
      store_item: {
        is_available: false
      }
    }
    
    @store_item.reload
    assert_not @store_item.is_available?
    
    # Make available again
    patch store_store_item_path(@store, @store_item), params: {
      store_item: {
        is_available: true
      }
    }
    
    @store_item.reload
    assert @store_item.is_available?
  end

  # Decimal precision tests
  test "should handle decimal quantities and prices" do
    sign_in @user
    
    post store_store_items_path(@store), params: {
      store_item: {
        food_id: @carrot.id,
        quantity: 12.75,
        unit_price: 4.99,
        price_unit: "per_100g"
      }
    }
    
    item = @store.store_items.find_by(food: @carrot)
    assert_not_nil item
    assert_in_delta 12.75, item.quantity, 0.01
    assert_in_delta 4.99, item.unit_price, 0.01
  end

  # Integration with food selection
  test "should populate available foods correctly in new form" do
    sign_in @user
    get new_store_store_item_path(@store)
    
    assert_response :success
    # @carrot should be available (not in store yet)
    assert_match @carrot.name, response.body
    # @apple should not be available (already in store)
    assert_no_match @apple.name, response.body
  end

  private

  def sign_in(user)
    super(user)
  end
end