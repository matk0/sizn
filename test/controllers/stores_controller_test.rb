require "test_helper"

class StoresControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @other_user = users(:two)
    @store = stores(:one)
    @other_store = stores(:two)
    @apple = foods(:apple)
    @carrot = foods(:carrot)
  end

  # Public show action tests (no authentication required)
  test "should show public store page without authentication" do
    get store_path(@store)
    assert_response :success
    assert_select "h1", text: @store.name
  end

  test "should show store items categorized by fruits and vegetables" do
    # Clear existing items to avoid duplicates
    @store.store_items.destroy_all
    
    # Create some store items
    @store.store_items.create!(food: @apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g", is_available: true)
    @store.store_items.create!(food: @carrot, quantity: 5, unit_price: 8.00, price_unit: "per_1kg", is_available: true)
    
    get store_path(@store)
    assert_response :success
    
    # Check response contains expected content
    assert_match @apple.name, response.body
    assert_match @carrot.name, response.body
  end

  test "should only show available store items" do
    # Clear existing items to avoid duplicates
    @store.store_items.destroy_all
    
    # Create available and unavailable items
    available_item = @store.store_items.create!(food: @apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g", is_available: true)
    unavailable_item = @store.store_items.create!(food: @carrot, quantity: 5, unit_price: 8.00, price_unit: "per_1kg", is_available: false)
    
    get store_path(@store)
    assert_response :success
    
    # Available item should be shown, unavailable should not
    assert_match @apple.name, response.body
    assert_no_match @carrot.name, response.body
  end

  test "should handle non-existent store" do
    get store_path(id: 99999)
    assert_response :not_found
  end

  # Authentication tests for protected actions
  test "should redirect to login for new action when not authenticated" do
    get new_store_path
    assert_redirected_to new_user_session_path
  end

  test "should redirect to login for create action when not authenticated" do
    post stores_path, params: { store: { name: "Test Store" } }
    assert_redirected_to new_user_session_path
  end

  test "should redirect to login for edit action when not authenticated" do
    get edit_store_path(@store)
    assert_redirected_to new_user_session_path
  end

  test "should redirect to login for update action when not authenticated" do
    patch store_path(@store), params: { store: { name: "Updated Name" } }
    assert_redirected_to new_user_session_path
  end

  test "should redirect to login for toggle_active action when not authenticated" do
    patch toggle_active_store_path(@store)
    assert_redirected_to new_user_session_path
  end

  # New store creation tests
  test "should show new store form for user without store" do
    # Ensure user doesn't have a store
    @other_user.store&.destroy
    @other_user.reload
    
    sign_in @other_user
    get new_store_path
    assert_response :success
    assert_select "form[action=?]", stores_path
    assert_select "input[name='store[name]']"
    assert_select "input[name='store[phone]']"
    assert_select "input[name='store[address]']"
  end

  test "should redirect user with existing store from new action" do
    sign_in @user  # @user already has @store
    get new_store_path
    assert_redirected_to @store
    assert_equal 'Už máte vytvorený e-stánok.', flash[:notice]
  end

  test "should create store with valid parameters" do
    # Use user without store and ensure clean state
    user_without_store = @other_user
    user_without_store.store&.destroy
    user_without_store.reload
    
    sign_in user_without_store
    
    assert_difference('Store.count') do
      post stores_path, params: {
        store: {
          name: "New Test Store",
          description: "A test store description",
          phone: "+421900123456",
          address: "Test Address 123, Bratislava",
          latitude: 48.1486,
          longitude: 17.1077
        }
      }
    end
    
    new_store = Store.last
    assert_redirected_to success_store_path(new_store)
    assert_equal 'E-stánok bol úspešne vytvorený!', flash[:notice]
    assert_equal "New Test Store", new_store.name
    assert_equal user_without_store, new_store.user
  end

  test "should not create store with invalid parameters" do
    user_without_store = @other_user
    user_without_store.store&.destroy
    user_without_store.reload
    
    sign_in user_without_store
    
    assert_no_difference('Store.count') do
      post stores_path, params: {
        store: {
          name: "",  # Invalid: blank name
          phone: "+421900123456",
          address: "Test Address"
        }
      }
    end
    
    assert_response :unprocessable_entity
    assert_select ".form-error-message"
  end

  test "should redirect user with existing store from create action" do
    sign_in @user  # @user already has @store
    
    assert_no_difference('Store.count') do
      post stores_path, params: {
        store: {
          name: "Another Store",
          phone: "+421900123456",
          address: "Test Address 123, Bratislava"
        }
      }
    end
    
    assert_redirected_to @store
    assert_equal 'Už máte vytvorený e-stánok.', flash[:notice]
  end

  # Store creation success page tests
  test "should show success page for store owner" do
    sign_in @user
    get success_store_path(@store)
    assert_response :success
    assert_match "Gratulujeme", response.body
  end

  test "should not show success page for non-owner" do
    sign_in @other_user
    get success_store_path(@store)
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie upravovať tento e-stánok.', flash[:alert]
  end

  # Edit store tests
  test "should show edit form for store owner" do
    sign_in @user
    get edit_store_path(@store)
    assert_response :success
    assert_select "form[action=?]", store_path(@store)
    assert_select "input[value=?]", @store.name
  end

  test "should not show edit form for non-owner" do
    sign_in @other_user
    get edit_store_path(@store)
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie upravovať tento e-stánok.', flash[:alert]
  end

  # Update store tests
  test "should update store with valid parameters for owner" do
    sign_in @user
    
    patch store_path(@store), params: {
      store: {
        name: "Updated Store Name",
        description: "Updated description",
        phone: "+421900654321"
      }
    }
    
    assert_redirected_to @store
    assert_equal 'E-stánok bol úspešne aktualizovaný.', flash[:notice]
    
    @store.reload
    assert_equal "Updated Store Name", @store.name
    assert_equal "Updated description", @store.description
    assert_equal "+421900654321", @store.phone
  end

  test "should not update store with invalid parameters" do
    sign_in @user
    original_name = @store.name
    
    patch store_path(@store), params: {
      store: {
        name: "",  # Invalid: blank name
        phone: "+421900654321"
      }
    }
    
    assert_response :unprocessable_entity
    assert_select ".form-error-message"
    
    @store.reload
    assert_equal original_name, @store.name
  end

  test "should not update store for non-owner" do
    sign_in @other_user
    original_name = @store.name
    
    patch store_path(@store), params: {
      store: {
        name: "Hacked Name"
      }
    }
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie upravovať tento e-stánok.', flash[:alert]
    
    @store.reload
    assert_equal original_name, @store.name
  end

  # Toggle active status tests
  test "should toggle store active status for owner" do
    sign_in @user
    original_status = @store.is_active
    
    patch toggle_active_store_path(@store)
    
    @store.reload
    assert_not_equal original_status, @store.is_active
    assert_redirected_to @store
    assert_match /(aktivovaný|deaktivovaný)/, flash[:notice]
  end

  test "should not toggle store active status for non-owner" do
    sign_in @other_user
    original_status = @store.is_active
    
    patch toggle_active_store_path(@store)
    
    assert_redirected_to @store
    assert_equal 'Nemáte oprávnenie upravovať tento e-stánok.', flash[:alert]
    
    @store.reload
    assert_equal original_status, @store.is_active
  end

  # Parameter filtering tests
  test "should only permit allowed store parameters" do
    sign_in @user
    original_user_id = @store.user_id
    
    patch store_path(@store), params: {
      store: {
        name: "Valid Name",
        user_id: @other_user.id,  # Should be filtered out
        is_active: false,         # Should be filtered out
        created_at: 1.day.ago     # Should be filtered out
      }
    }
    
    @store.reload
    assert_equal "Valid Name", @store.name
    assert_equal original_user_id, @store.user_id  # Should not change
    # is_active should not change through regular update (only through toggle_active)
  end

  # Profile picture upload tests
  test "should handle profile picture upload" do
    sign_in @user
    
    # Mock file upload
    file = fixture_file_upload('test_image.jpg', 'image/jpeg')
    
    patch store_path(@store), params: {
      store: {
        name: @store.name,
        profile_picture: file
      }
    }
    
    assert_redirected_to @store
    @store.reload
    assert @store.profile_picture.attached?
  end

  # Route and path tests
  test "should use correct routes" do
    assert_routing({ path: "/stores/1", method: :get }, 
                   { controller: "stores", action: "show", id: "1" })
    assert_routing({ path: "/stores/new", method: :get }, 
                   { controller: "stores", action: "new" })
    assert_routing({ path: "/stores", method: :post }, 
                   { controller: "stores", action: "create" })
    assert_routing({ path: "/stores/1/edit", method: :get }, 
                   { controller: "stores", action: "edit", id: "1" })
    assert_routing({ path: "/stores/1", method: :patch }, 
                   { controller: "stores", action: "update", id: "1" })
  end

  # Error handling tests
  test "should handle missing store gracefully" do
    sign_in @user
    
    get edit_store_path(id: 99999)
    assert_response :not_found
  end

  # Instance variable assignment tests (basic functionality verification)
  test "should render show action successfully" do
    get store_path(@store)
    assert_response :success
    assert_match @store.name, response.body
  end

  test "should render new action for authenticated user without store" do
    user_without_store = @other_user
    user_without_store.store&.destroy
    user_without_store.reload
    
    sign_in user_without_store
    get new_store_path
    
    assert_response :success
    assert_match "e-stánok", response.body
  end
end