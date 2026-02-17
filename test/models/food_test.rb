require "test_helper"

class FoodTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    food = foods(:apple)
    assert food.valid?
  end

  test "should allow creation without name for now" do
    food = Food.new(kind: "fruit")
    assert food.valid?
  end

  test "should have many interests" do
    food = foods(:apple)
    assert_respond_to food, :interests
  end

  test "harvest months should be an array" do
    food = foods(:apple)
    assert_kind_of Array, food.harvest_months
  end

  test "storage months should be an array" do
    food = foods(:apple)
    assert_kind_of Array, food.storage_months
  end
end
