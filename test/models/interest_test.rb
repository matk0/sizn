require "test_helper"

class InterestTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    interest = interests(:one)
    assert interest.valid?
  end

  test "should require name" do
    interest = Interest.new(food: foods(:apple), user: users(:one))
    assert_not interest.valid?
    assert_includes interest.errors[:name], "can't be blank"
  end

  test "should belong to food" do
    interest = interests(:one)
    assert_respond_to interest, :food
    assert_kind_of Food, interest.food
  end

  test "should belong to user" do
    interest = interests(:one)
    assert_respond_to interest, :user
    assert_kind_of User, interest.user
  end

  test "should require food" do
    interest = Interest.new(name: "Test interest", user: users(:one))
    assert_not interest.valid?
    assert_includes interest.errors[:food], "must exist"
  end

  test "should require user" do
    interest = Interest.new(name: "Test interest", food: foods(:apple))
    assert_not interest.valid?
    assert_includes interest.errors[:user], "must exist"
  end
end
