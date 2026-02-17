require "test_helper"

class Api::V1::StoresControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @other_user = users(:two)
    @store = stores(:one)
    @other_store = stores(:two)
  end

  # Index action tests (public, no auth required)
  test "should get stores index without authentication" do
    get api_v1_stores_path, headers: { 'Accept' => 'application/json' }
    
    assert_response :success
    json = JSON.parse(response.body)
    assert json.key?('stores')
    assert json['stores'].is_a?(Array)
  end

  test "should only return active stores in index" do
    # Make one store inactive
    @store.update!(is_active: false)
    
    get api_v1_stores_path, headers: { 'Accept' => 'application/json' }
    
    assert_response :success
    json = JSON.parse(response.body)
    
    # Should only include active stores
    store_ids = json['stores'].map { |s| s['id'] }
    assert_not_includes store_ids, @store.id
    assert_includes store_ids, @other_store.id
  end

  # Show action tests (public, no auth required)
  test "should show store without authentication" do
    get api_v1_store_path(@store), headers: { 'Accept' => 'application/json' }
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('store')
    assert json.key?('items')
    assert_equal @store.id, json['store']['id']
    assert_equal @store.name, json['store']['name']
  end

  test "should return 404 for non-existent store" do
    get api_v1_store_path(id: 99999), headers: { 'Accept' => 'application/json' }
    
    assert_response :not_found
    json = JSON.parse(response.body)
    assert json.key?('error')
  end

  # Create action tests (authentication required)
  test "should require authentication for create" do
    post api_v1_stores_path, 
         params: { store: { name: "Test Store" } },
         headers: { 'Accept' => 'application/json' }
    
    assert_response :unauthorized
  end

  test "should create store with valid parameters" do
    # Use user without store
    user_without_store = @other_user
    user_without_store.store&.destroy
    user_without_store.reload
    
    assert_difference('Store.count') do
      post api_v1_stores_path,
           params: {
             store: {
               name: "New API Store",
               description: "Created via API",
               phone: "+421900123456",
               address: "API Street 123, Bratislava",
               latitude: 48.1486,
               longitude: 17.1077
             }
           }.to_json,
           headers: auth_headers_for(user_without_store)
    end
    
    assert_response :created
    json = JSON.parse(response.body)
    
    assert json.key?('store')
    assert json.key?('message')
    assert_equal "New API Store", json['store']['name']
    assert_equal user_without_store.id, json['store']['owner']['id']
  end

  test "should not create store if user already has one" do
    # @user already has @store
    
    assert_no_difference('Store.count') do
      post api_v1_stores_path,
           params: {
             store: {
               name: "Another Store"
             }
           }.to_json,
           headers: auth_headers_for(@user)
    end
    
    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    
    assert json.key?('error')
    assert json.key?('existing_store')
    assert_match /už máte/i, json['error']
  end

  test "should not create store with invalid parameters" do
    user_without_store = @other_user
    user_without_store.store&.destroy
    user_without_store.reload
    
    assert_no_difference('Store.count') do
      post api_v1_stores_path,
           params: {
             store: {
               name: "",  # Invalid: blank name
               phone: "+421900123456"
             }
           }.to_json,
           headers: auth_headers_for(user_without_store)
    end
    
    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    
    assert json.key?('errors')
    assert json.key?('field_errors')
  end

  # Update action tests (authentication + authorization required)
  test "should require authentication for update" do
    patch api_v1_store_path(@store),
          params: { store: { name: "Updated Name" } },
          headers: { 'Accept' => 'application/json' }
    
    assert_response :unauthorized
  end

  test "should update store for owner" do
    
    patch api_v1_store_path(@store),
          params: {
            store: {
              name: "Updated Store Name",
              description: "Updated via API"
            }
          }.to_json,
          headers: auth_headers_for(@user)
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('store')
    assert json.key?('message')
    assert_equal "Updated Store Name", json['store']['name']
    assert_equal "Updated via API", json['store']['description']
    
    @store.reload
    assert_equal "Updated Store Name", @store.name
  end

  test "should not update store for non-owner" do
    original_name = @store.name
    
    patch api_v1_store_path(@store),
          params: {
            store: {
              name: "Hacked Name"
            }
          }.to_json,
          headers: auth_headers_for(@other_user)
    
    assert_response :forbidden
    json = JSON.parse(response.body)
    assert json.key?('error')
    
    @store.reload
    assert_equal original_name, @store.name
  end

  # Toggle active action tests
  test "should toggle store active status for owner" do
    original_status = @store.is_active
    
    patch toggle_active_api_v1_store_path(@store),
          headers: auth_headers_for(@user)
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('store')
    assert json.key?('message')
    
    @store.reload
    assert_not_equal original_status, @store.is_active
  end

  test "should not toggle store active status for non-owner" do
    original_status = @store.is_active
    
    patch toggle_active_api_v1_store_path(@store),
          headers: auth_headers_for(@other_user)
    
    assert_response :forbidden
    json = JSON.parse(response.body)
    assert json.key?('error')
    
    @store.reload
    assert_equal original_status, @store.is_active
  end

  # Destroy action tests
  test "should delete store for owner" do
    
    assert_difference('Store.count', -1) do
      delete api_v1_store_path(@store),
             headers: auth_headers_for(@user)
    end
    
    assert_response :success
    json = JSON.parse(response.body)
    assert json.key?('message')
  end

  test "should not delete store for non-owner" do
    
    assert_no_difference('Store.count') do
      delete api_v1_store_path(@store),
             headers: auth_headers_for(@other_user)
    end
    
    assert_response :forbidden
  end

  # JSON response structure tests
  test "should return correct store JSON structure" do
    get api_v1_store_path(@store), headers: { 'Accept' => 'application/json' }
    
    assert_response :success
    json = JSON.parse(response.body)
    
    store_data = json['store']
    required_fields = %w[id name description phone address latitude longitude is_active created_at updated_at total_items total_available_items owner]
    
    required_fields.each do |field|
      assert store_data.key?(field), "Missing field: #{field}"
    end
    
    # Check owner structure
    owner_fields = %w[id name email]
    owner_fields.each do |field|
      assert store_data['owner'].key?(field), "Missing owner field: #{field}"
    end
  end

  test "should return store items in show response" do
    # Add some items to the store
    @store.store_items.destroy_all
    apple = foods(:apple)
    carrot = foods(:carrot)
    
    @store.store_items.create!(food: apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g", is_available: true)
    @store.store_items.create!(food: carrot, quantity: 5, unit_price: 8.00, price_unit: "per_1kg", is_available: true)
    
    get api_v1_store_path(@store), headers: { 'Accept' => 'application/json' }
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('items')
    assert_equal 2, json['items'].length
    
    # Check item structure
    item = json['items'].first
    required_item_fields = %w[id food_id food_name food_kind quantity unit_price price_unit is_available created_at updated_at]
    
    required_item_fields.each do |field|
      assert item.key?(field), "Missing item field: #{field}"
    end
  end

  private

  def sign_in(user)
    super(user)
  end
end