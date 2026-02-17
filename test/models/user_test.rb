require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    user = users(:one)
    assert user.valid?
  end

  test "should allow blank name" do
    user = User.new(email: "test@example.com", password: "password123", gdpr_consent: true)
    assert user.valid?
  end

  test "should require email" do
    user = User.new(name: "Test User", password: "password123", gdpr_consent: true)
    assert_not user.valid?
    assert_includes user.errors[:email], "can't be blank"
  end

  test "should have many interests" do
    user = users(:one)
    assert_respond_to user, :interests
  end
end
