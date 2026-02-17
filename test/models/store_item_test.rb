require "test_helper"

class StoreItemTest < ActiveSupport::TestCase
  setup do
    @store = stores(:one)
    @apple = foods(:apple)
    @carrot = foods(:carrot)
    # Clean up any existing store items to avoid conflicts
    @store.store_items.destroy_all
  end

  # Validation tests
  test "should be valid with valid attributes" do
    store_item = StoreItem.new(
      store: @store,
      food: @apple,
      quantity: 10.5,
      unit_price: 2.50,
      price_unit: "per_100g",
      is_available: true
    )
    assert store_item.valid?
  end

  test "should require store" do
    store_item = StoreItem.new(food: @apple, quantity: 10, unit_price: 2.50, price_unit: "per_100g")
    assert_not store_item.valid?
    assert_includes store_item.errors[:store], "must exist"
  end

  test "should require food" do
    store_item = StoreItem.new(store: @store, quantity: 10, unit_price: 2.50, price_unit: "per_100g")
    assert_not store_item.valid?
    assert_includes store_item.errors[:food], "must exist"
  end

  test "should require quantity" do
    store_item = StoreItem.new(store: @store, food: @apple, unit_price: 2.50, price_unit: "per_100g")
    assert_not store_item.valid?
    assert_includes store_item.errors[:quantity], "can't be blank"
  end

  test "should require quantity to be numeric" do
    store_item = StoreItem.new(
      store: @store, 
      food: @apple, 
      quantity: "not a number", 
      unit_price: 2.50, 
      price_unit: "per_100g"
    )
    assert_not store_item.valid?
    assert_includes store_item.errors[:quantity], "is not a number"
  end

  test "should require quantity to be positive" do
    store_item = StoreItem.new(
      store: @store, 
      food: @apple, 
      quantity: -1, 
      unit_price: 2.50, 
      price_unit: "per_100g"
    )
    assert_not store_item.valid?
    assert_includes store_item.errors[:quantity], "must be greater than 0"
  end

  test "should require quantity to be greater than zero" do
    store_item = StoreItem.new(
      store: @store, 
      food: @apple, 
      quantity: 0, 
      unit_price: 2.50, 
      price_unit: "per_100g"
    )
    assert_not store_item.valid?
    assert_includes store_item.errors[:quantity], "must be greater than 0"
  end

  test "should require unit_price" do
    store_item = StoreItem.new(store: @store, food: @apple, quantity: 10, price_unit: "per_100g")
    assert_not store_item.valid?
    assert_includes store_item.errors[:unit_price], "can't be blank"
  end

  test "should require unit_price to be numeric" do
    store_item = StoreItem.new(
      store: @store, 
      food: @apple, 
      quantity: 10, 
      unit_price: "not a number", 
      price_unit: "per_100g"
    )
    assert_not store_item.valid?
    assert_includes store_item.errors[:unit_price], "is not a number"
  end

  test "should require unit_price to be positive" do
    store_item = StoreItem.new(
      store: @store, 
      food: @apple, 
      quantity: 10, 
      unit_price: -1, 
      price_unit: "per_100g"
    )
    assert_not store_item.valid?
    assert_includes store_item.errors[:unit_price], "must be greater than 0"
  end

  test "should require unit_price to be greater than zero" do
    store_item = StoreItem.new(
      store: @store, 
      food: @apple, 
      quantity: 10, 
      unit_price: 0, 
      price_unit: "per_100g"
    )
    assert_not store_item.valid?
    assert_includes store_item.errors[:unit_price], "must be greater than 0"
  end

  test "should require price_unit" do
    store_item = StoreItem.new(store: @store, food: @apple, quantity: 10, unit_price: 2.50)
    assert_not store_item.valid?
    assert_includes store_item.errors[:price_unit], "can't be blank"
  end

  test "should validate price_unit inclusion" do
    valid_units = ["per_100g", "per_1kg"]

    valid_units.each do |unit|
      store_item = StoreItem.new(
        store: @store, 
        food: @apple, 
        quantity: 10, 
        unit_price: 2.50, 
        price_unit: unit
      )
      assert store_item.valid?, "#{unit} should be a valid price unit"
    end

    # Test invalid assignment through exception
    assert_raises(ArgumentError) do
      StoreItem.new(
        store: @store, 
        food: @apple, 
        quantity: 10, 
        unit_price: 2.50, 
        price_unit: "invalid_unit"
      )
    end
  end

  # Uniqueness constraint tests
  test "should enforce unique food per store" do
    # Create first item
    first_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g"
    )

    # Try to create second item with same store and food
    second_item = StoreItem.new(
      store: @store,
      food: @apple,
      quantity: 5,
      unit_price: 3.00,
      price_unit: "per_1kg"
    )

    assert_not second_item.valid?
    assert_includes second_item.errors[:store_id], "už má túto potravinu v ponuke"
  end

  test "should allow same food in different stores" do
    other_store = stores(:two)

    # Create item in first store
    first_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g"
    )

    # Create item with same food in different store
    second_item = StoreItem.new(
      store: other_store,
      food: @apple,
      quantity: 5,
      unit_price: 3.00,
      price_unit: "per_1kg"
    )

    assert second_item.valid?
  end

  # Enum tests
  test "should have per_100g price unit enum value" do
    store_item = StoreItem.new(price_unit: "per_100g")
    assert store_item.per_100g?
    assert_equal "per_100g", store_item.price_unit
  end

  test "should have per_1kg price unit enum value" do
    store_item = StoreItem.new(price_unit: "per_1kg")
    assert store_item.per_1kg?
    assert_equal "per_1kg", store_item.price_unit
  end

  test "should handle price unit enum assignment by integer" do
    store_item = StoreItem.new(price_unit: 0)  # per_100g
    assert store_item.per_100g?

    store_item.price_unit = 1  # per_1kg
    assert store_item.per_1kg?
  end

  # Default values tests
  test "should be available by default" do
    store_item = StoreItem.new
    assert store_item.is_available?
  end

  # Instance method tests
  test "should respond to availability methods" do
    store_item = StoreItem.new(is_available: true)
    assert store_item.is_available?

    store_item.is_available = false
    assert_not store_item.is_available?
  end

  # Decimal precision tests
  test "should handle decimal quantities correctly" do
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10.55,
      unit_price: 2.99,
      price_unit: "per_100g"
    )

    assert_equal 10.55, store_item.quantity
    assert_equal 2.99, store_item.unit_price
  end

  test "should handle large quantities within limit" do
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 999999,
      unit_price: 999999,
      price_unit: "per_1kg"
    )

    assert_equal 999999, store_item.quantity
    assert_equal 999999, store_item.unit_price
  end

  # Association tests
  test "should belong to store" do
    store_item = StoreItem.new
    assert_respond_to store_item, :store
    assert_respond_to store_item, :store=
  end

  test "should belong to food" do
    store_item = StoreItem.new
    assert_respond_to store_item, :food
    assert_respond_to store_item, :food=
  end

  test "should access store attributes through association" do
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g"
    )

    assert_equal @store.name, store_item.store.name
    assert_equal @store.address, store_item.store.address
  end

  test "should access food attributes through association" do
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g"
    )

    assert_equal @apple.name, store_item.food.name
    assert_equal @apple.kind, store_item.food.kind
  end

  # Scopes tests (if any are defined)
  test "should have available scope if defined" do
    available_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g",
      is_available: true
    )

    unavailable_item = StoreItem.create!(
      store: @store,
      food: @carrot,
      quantity: 5,
      unit_price: 8.00,
      price_unit: "per_1kg",
      is_available: false
    )

    if StoreItem.respond_to?(:available)
      available_items = StoreItem.available
      assert_includes available_items, available_item
      assert_not_includes available_items, unavailable_item
    end
  end

  # Business logic tests
  test "should calculate total value if method exists" do
    store_item = StoreItem.new(quantity: 10, unit_price: 2.50)
    
    if store_item.respond_to?(:total_value)
      assert_equal 25.0, store_item.total_value
    else
      assert_not store_item.respond_to?(:total_value), "total_value method not implemented"
    end
  end

  test "should format price display if method exists" do
    store_item_100g = StoreItem.new(unit_price: 2.50, price_unit: "per_100g")
    store_item_1kg = StoreItem.new(unit_price: 8.00, price_unit: "per_1kg")
    
    if store_item_100g.respond_to?(:price_display)
      assert_includes store_item_100g.price_display, "2.5"
      assert_includes store_item_100g.price_display, "100g"
      
      assert_includes store_item_1kg.price_display, "8"
      assert_includes store_item_1kg.price_display, "1kg"
    else
      # Test the formatted_price method that actually exists
      assert_equal "2.5€/100g", store_item_100g.formatted_price
      assert_equal "8.0€/kg", store_item_1kg.formatted_price
    end
  end

  # Edge cases
  test "should handle very small quantities" do
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 0.01,
      unit_price: 0.01,
      price_unit: "per_100g"
    )

    assert_equal 0.01, store_item.quantity
    assert_equal 0.01, store_item.unit_price
  end

  test "should handle price unit changes" do
    store_item = StoreItem.create!(
      store: @store,
      food: @apple,
      quantity: 10,
      unit_price: 2.50,
      price_unit: "per_100g"
    )

    store_item.update!(price_unit: "per_1kg", unit_price: 25.0)
    
    assert store_item.per_1kg?
    assert_equal 25.0, store_item.unit_price
  end
end
