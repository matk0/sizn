require "test_helper"

class StoreTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @other_user = users(:two)
    @user_without_store = users(:two)
    # Ensure the user doesn't have a store for these tests
    @user_without_store.store&.destroy
    @user_without_store.reload
  end

  # Validation tests
  test "should be valid with valid attributes" do
    store = Store.new(
      user: @user_without_store,
      name: "Test Store",
      description: "A test store",
      phone: "+421900123456",
      address: "Test Street 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077
    )
    assert store.valid?
  end

  test "should require name" do
    store = Store.new(user: @user_without_store)
    assert_not store.valid?
    assert_includes store.errors[:name], "can't be blank"
  end

  test "should require name to be at least 2 characters" do
    store = Store.new(user: @user_without_store, name: "A")
    assert_not store.valid?
    assert_includes store.errors[:name], "is too short (minimum is 2 characters)"
  end

  test "should require name to be no more than 100 characters" do
    store = Store.new(user: @user_without_store, name: "A" * 101)
    assert_not store.valid?
    assert_includes store.errors[:name], "is too long (maximum is 100 characters)"
  end

  test "should require phone" do
    store = Store.new(user: @user_without_store, name: "Test Store")
    assert_not store.valid?
    assert_includes store.errors[:phone], "can't be blank"
  end

  test "should require phone to be no more than 20 characters" do
    store = Store.new(user: @user_without_store, name: "Test Store", phone: "1" * 21)
    assert_not store.valid?
    assert_includes store.errors[:phone], "is too long (maximum is 20 characters)"
  end

  test "should require address" do
    store = Store.new(user: @user_without_store, name: "Test Store", phone: "+421900123456")
    assert_not store.valid?
    assert_includes store.errors[:address], "can't be blank"
  end

  test "should require address to be at least 10 characters" do
    store = Store.new(
      user: @user_without_store, 
      name: "Test Store", 
      phone: "+421900123456", 
      address: "Short"
    )
    assert_not store.valid?
    assert_includes store.errors[:address], "is too short (minimum is 10 characters)"
  end

  test "should require address to be no more than 200 characters" do
    store = Store.new(
      user: @user_without_store, 
      name: "Test Store", 
      phone: "+421900123456", 
      address: "A" * 201
    )
    assert_not store.valid?
    assert_includes store.errors[:address], "is too long (maximum is 200 characters)"
  end

  test "should require latitude" do
    store = Store.new(
      user: @user_without_store, 
      name: "Test Store", 
      phone: "+421900123456", 
      address: "Test Street 123"
    )
    assert_not store.valid?
    assert_includes store.errors[:latitude], "can't be blank"
  end

  test "should require longitude" do
    store = Store.new(
      user: @user_without_store, 
      name: "Test Store", 
      phone: "+421900123456", 
      address: "Test Street 123",
      latitude: 48.1486
    )
    assert_not store.valid?
    assert_includes store.errors[:longitude], "can't be blank"
  end

  test "should require latitude to be numeric" do
    store = Store.new(
      user: @user_without_store, 
      name: "Test Store", 
      phone: "+421900123456", 
      address: "Test Street 123",
      latitude: "not a number",
      longitude: 17.1077
    )
    assert_not store.valid?
    assert_includes store.errors[:latitude], "is not a number"
  end

  test "should require longitude to be numeric" do
    store = Store.new(
      user: @user_without_store, 
      name: "Test Store", 
      phone: "+421900123456", 
      address: "Test Street 123",
      latitude: 48.1486,
      longitude: "not a number"
    )
    assert_not store.valid?
    assert_includes store.errors[:longitude], "is not a number"
  end

  test "should allow description to be blank" do
    store = Store.new(
      user: @user_without_store,
      name: "Test Store",
      phone: "+421900123456",
      address: "Test Street 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077,
      description: ""
    )
    assert store.valid?
  end

  test "should require description to be no more than 1000 characters" do
    store = Store.new(
      user: @user_without_store,
      name: "Test Store",
      description: "A" * 1001
    )
    assert_not store.valid?
    assert_includes store.errors[:description], "is too long (maximum is 1000 characters)"
  end

  # User association tests
  test "should require user" do
    store = Store.new(name: "Test Store")
    assert_not store.valid?
    assert_includes store.errors[:user], "must exist"
  end

  test "should enforce one store per user" do
    # Create first store
    first_store = Store.create!(
      user: @user_without_store,
      name: "First Store",
      phone: "+421900123456",
      address: "Test Street 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077
    )

    # Try to create second store for same user
    second_store = Store.new(
      user: @user_without_store,
      name: "Second Store",
      phone: "+421900654321",
      address: "Another Street 456, Košice",
      latitude: 48.7164,
      longitude: 21.2611
    )
    
    assert_not second_store.valid?
    assert_includes second_store.errors[:user_id], "has already been taken"
  end

  # Scope tests
  test "active scope should return only active stores" do
    # Create new users to avoid conflicts
    active_user = User.create!(email: "active@test.com", password: "password123", gdpr_consent: true)
    inactive_user = User.create!(email: "inactive@test.com", password: "password123", gdpr_consent: true)
    
    active_store = Store.create!(
      user: active_user,
      name: "Active Store",
      phone: "+421900123456",
      address: "Test Street 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077,
      is_active: true
    )

    inactive_store = Store.create!(
      user: inactive_user,
      name: "Inactive Store",
      phone: "+421900654321",
      address: "Another Street 456, Košice",
      latitude: 48.7164,
      longitude: 21.2611,
      is_active: false
    )

    active_stores = Store.active
    assert_includes active_stores, active_store
    assert_not_includes active_stores, inactive_store
  end

  test "inactive scope should return only inactive stores" do
    # Create new users to avoid conflicts
    active_user2 = User.create!(email: "active2@test.com", password: "password123", gdpr_consent: true)
    inactive_user2 = User.create!(email: "inactive2@test.com", password: "password123", gdpr_consent: true)
    
    active_store = Store.create!(
      user: active_user2,
      name: "Active Store",
      phone: "+421900123456",
      address: "Test Street 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077,
      is_active: true
    )

    inactive_store = Store.create!(
      user: inactive_user2,
      name: "Inactive Store",
      phone: "+421900654321",
      address: "Another Street 456, Košice",
      latitude: 48.7164,
      longitude: 21.2611,
      is_active: false
    )

    inactive_stores = Store.inactive
    assert_includes inactive_stores, inactive_store
    assert_not_includes inactive_stores, active_store
  end

  # Instance method tests
  test "active? should return store activity status" do
    store = Store.new(is_active: true)
    assert store.active?

    store.is_active = false
    assert_not store.active?
  end

  test "has_location? should return true when coordinates are present" do
    store = Store.new(latitude: 48.1486, longitude: 17.1077)
    assert store.has_location?
  end

  test "has_location? should return false when coordinates are missing" do
    store = Store.new(latitude: nil, longitude: 17.1077)
    assert_not store.has_location?

    store = Store.new(latitude: 48.1486, longitude: nil)
    assert_not store.has_location?

    store = Store.new(latitude: nil, longitude: nil)
    assert_not store.has_location?
  end

  # Store items counting tests
  test "total_items should return count of all store items" do
    store = stores(:one)
    apple = foods(:apple)
    carrot = foods(:carrot)

    # Clear existing items
    store.store_items.destroy_all

    # Add some items
    store.store_items.create!(food: apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g")
    store.store_items.create!(food: carrot, quantity: 5, unit_price: 8.00, price_unit: "per_1kg")

    assert_equal 2, store.total_items
  end

  test "total_available_items should return count of available store items only" do
    store = stores(:one)
    apple = foods(:apple)
    carrot = foods(:carrot)

    # Clear existing items
    store.store_items.destroy_all

    # Add available and unavailable items
    store.store_items.create!(food: apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g", is_available: true)
    store.store_items.create!(food: carrot, quantity: 5, unit_price: 8.00, price_unit: "per_1kg", is_available: false)

    assert_equal 1, store.total_available_items
  end

  # Distance calculation tests
  test "distance_to should calculate distance between two stores" do
    store1 = Store.new(latitude: 48.1486, longitude: 17.1077)  # Bratislava
    store2 = Store.new(latitude: 48.7164, longitude: 21.2611)  # Košice

    distance = store1.distance_to(store2)
    
    # Distance between Bratislava and Košice is approximately 313 km
    assert_in_delta 313, distance, 5  # Allow 5km tolerance
  end

  test "distance_to should return nil when current store has no location" do
    store1 = Store.new(latitude: nil, longitude: 17.1077)
    store2 = Store.new(latitude: 48.7164, longitude: 21.2611)

    assert_nil store1.distance_to(store2)
  end

  test "distance_to should return nil when target has no location" do
    store1 = Store.new(latitude: 48.1486, longitude: 17.1077)
    store2 = Store.new(latitude: nil, longitude: 21.2611)

    assert_nil store1.distance_to(store2)
  end

  test "distance_to should work with user objects" do
    store = Store.new(latitude: 48.1486, longitude: 17.1077)
    user = User.new(latitude: 48.7164, longitude: 21.2611)

    distance = store.distance_to(user)
    assert_in_delta 313, distance, 5
  end

  # GDPR compliance tests
  test "anonymize! should anonymize store data" do
    store = Store.create!(
      user: @user_without_store,
      name: "Personal Store",
      description: "My personal farm store",
      phone: "+421900123456",
      address: "Personal Address 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077
    )

    # Add some store items
    apple = foods(:apple)
    store.store_items.create!(food: apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g")

    store.anonymize!

    store.reload
    assert_equal "Anonymizovaná predajňa", store.name
    assert_equal "Anonymizovaný obsah predajne", store.description

    # Check that store items were anonymized
    store.store_items.each do |item|
      assert_equal 0, item.quantity
      assert_equal 0, item.unit_price
      assert_not item.is_available?
    end
  end

  # Association tests
  test "should destroy dependent store items when store is destroyed" do
    store = Store.create!(
      user: @user_without_store,
      name: "Test Store",
      phone: "+421900123456",
      address: "Test Street 123, Bratislava",
      latitude: 48.1486,
      longitude: 17.1077
    )

    apple = foods(:apple)
    store_item = store.store_items.create!(food: apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g")

    store_item_id = store_item.id
    store.destroy

    assert_nil StoreItem.find_by(id: store_item_id)
  end

  test "should have profile picture attachment" do
    store = Store.new
    assert_respond_to store, :profile_picture
  end

  # Default values tests
  test "should be active by default" do
    store = Store.new
    assert store.is_active?
  end
end
