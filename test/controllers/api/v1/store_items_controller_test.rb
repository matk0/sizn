require "test_helper"

class Api::V1::StoreItemsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @other_user = users(:two)
    @store = stores(:one)
    @other_store = stores(:two)
    @apple = foods(:apple)
    @carrot = foods(:carrot)
    
    # Clear existing store items and create test data
    @store.store_items.destroy_all
    @store_item = @store.store_items.create!(
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g",
      is_available: true
    )
  end

  # Authentication tests
  test "should require authentication for all actions" do
    # Index
    get api_v1_store_store_items_path(@store), headers: { 'Accept' => 'application/json' }
    assert_response :unauthorized

    # Create
    post api_v1_store_store_items_path(@store), 
         params: { store_item: { food_id: @carrot.id } },
         headers: { 'Accept' => 'application/json' }
    assert_response :unauthorized

    # Update
    patch api_v1_store_store_item_path(@store, @store_item),
          params: { store_item: { quantity: 20 } },
          headers: { 'Accept' => 'application/json' }
    assert_response :unauthorized

    # Destroy
    delete api_v1_store_store_item_path(@store, @store_item),
           headers: { 'Accept' => 'application/json' }
    assert_response :unauthorized
  end

  # Authorization tests (store ownership)
  test "should deny access to non-store-owner" do

    # Index
    get api_v1_store_store_items_path(@store), headers: auth_headers_for(@other_user)
    assert_response :forbidden

    # Create
    post api_v1_store_store_items_path(@store),
         params: { store_item: { food_id: @carrot.id } }.to_json,
         headers: auth_headers_for(@other_user)
    assert_response :forbidden
  end

  # Index action tests
  test "should get store items index for store owner" do
    
    get api_v1_store_store_items_path(@store), headers: auth_headers_for(@user)
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('store')
    assert json.key?('items')
    assert json.key?('fruits')
    assert json.key?('vegetables')
    
    assert_equal @store.id, json['store']['id']
    assert_equal 1, json['items'].length
  end

  # Create action tests
  test "should create store item with valid parameters" do
    # Authenticated as @user
    
    assert_difference('@store.store_items.count') do
      post api_v1_store_store_items_path(@store),
           params: {
             store_item: {
               food_id: @carrot.id,
               quantity: 15.5,
               unit_price: 3.75,
               price_unit: "per_100g",
               is_available: true
             }
           }.to_json,
           headers: auth_headers_for(@user)
    end
    
    assert_response :created
    json = JSON.parse(response.body)
    
    assert json.key?('item')
    assert json.key?('message')
    assert_equal @carrot.id, json['item']['food_id']
    assert_equal @carrot.name, json['item']['food_name']
  end

  test "should not create store item with invalid parameters" do
    # Authenticated as @user
    
    assert_no_difference('@store.store_items.count') do
      post api_v1_store_store_items_path(@store),
           params: {
             store_item: {
               food_id: @carrot.id,
               quantity: "",  # Invalid: blank quantity
               unit_price: 3.75,
               price_unit: "per_100g"
             }
           }.to_json,
           headers: auth_headers_for(@user)
    end
    
    assert_response :unprocessable_entity
    json = JSON.parse(response.body)
    
    assert json.key?('errors')
    assert json.key?('field_errors')
    assert json.key?('available_foods')
  end

  # Update action tests
  test "should update store item with valid parameters" do
    # Authenticated as @user
    
    patch api_v1_store_store_item_path(@store, @store_item),
          params: {
            store_item: {
              quantity: 20.0,
              unit_price: 3.00,
              price_unit: "per_1kg",
              is_available: false
            }
          }.to_json,
          headers: auth_headers_for(@user)
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('item')
    assert json.key?('message')
    assert_equal "20.0", json['item']['quantity'].to_s
    assert_equal "per_1kg", json['item']['price_unit']
    assert_equal false, json['item']['is_available']
  end

  # Destroy action tests
  test "should delete store item for owner" do
    # Authenticated as @user
    food_name = @store_item.food.name
    
    assert_difference('@store.store_items.count', -1) do
      delete api_v1_store_store_item_path(@store, @store_item),
             headers: auth_headers_for(@user)
    end
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('message')
    assert_match food_name, json['message']
  end

  # New action tests (for available foods)
  test "should get available foods for new item" do
    # Authenticated as @user
    
    get new_api_v1_store_store_item_path(@store), headers: auth_headers_for(@user)
    
    assert_response :success
    json = JSON.parse(response.body)
    
    assert json.key?('available_foods')
    assert json.key?('price_units')
    
    # @carrot should be available (not in store), @apple should not (already in store)
    food_ids = json['available_foods'].map { |f| f['id'] }
    assert_includes food_ids, @carrot.id
    assert_not_includes food_ids, @apple.id
  end

  # Error handling tests
  test "should handle non-existent store" do
    # Authenticated as @user
    
    get api_v1_store_store_items_path(store_id: 99999), headers: auth_headers_for(@user)
    assert_response :not_found
    
    json = JSON.parse(response.body)
    assert json.key?('error')
  end

  test "should handle non-existent store item" do
    # Authenticated as @user
    
    patch api_v1_store_store_item_path(@store, id: 99999),
          params: { store_item: { quantity: 20 } }.to_json,
          headers: auth_headers_for(@user)
    
    assert_response :not_found
    json = JSON.parse(response.body)
    assert json.key?('error')
  end

  # JSON structure tests
  test "should return correct store item JSON structure" do
    # Authenticated as @user
    
    get api_v1_store_store_items_path(@store), headers: auth_headers_for(@user)
    
    assert_response :success
    json = JSON.parse(response.body)
    
    item = json['items'].first
    required_fields = %w[id food_id food_name food_kind quantity unit_price price_unit price_display is_available created_at updated_at food]
    
    required_fields.each do |field|
      assert item.key?(field), "Missing field: #{field}"
    end
    
    # Check nested food structure
    food_fields = %w[id name kind harvest_months storage_months]
    food_fields.each do |field|
      assert item['food'].key?(field), "Missing food field: #{field}"
    end
  end

  private

  def sign_in(user)
    super(user)
  end
end