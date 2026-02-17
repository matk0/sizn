require "application_system_test_case"

class InterestMatchingTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers
  include ActiveJob::TestHelper

  setup do
    @apple = foods(:apple)
    @buyer_user = users(:one)
    @seller_user = users(:two)
  end

  test "automatically creates matches when opposite interests are created" do
    # Clear any existing data that might interfere
    InterestMatch.destroy_all
    Interest.destroy_all
    
    # Create interests directly to test the matching logic
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    perform_enqueued_jobs
    assert_equal 0, InterestMatch.count, "No matches should exist with only buy interest"
    
    # Create sell interest (should trigger matching)
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Predám jablká",
      interest_type: :sell
    )
    
    # Process background jobs to trigger matching
    perform_enqueued_jobs
    
    # Verify match was created
    assert_equal 1, InterestMatch.count, "Should have created exactly one match"
    
    match = InterestMatch.find_by(
      buyer_interest: buy_interest,
      seller_interest: sell_interest
    )
    assert_not_nil match
    assert_equal "active", match.status
    assert_not_nil match.matched_at
  end

  test "displays matches in user dashboard" do
    # Create interests and match
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Predám jablká z vlastnej záhrady",
      interest_type: :sell
    )
    
    match = InterestMatch.create!(
      buyer_interest: buy_interest,
      seller_interest: sell_interest,
      matched_at: Time.current,
      status: :active
    )
    
    # Check buyer's dashboard
    sign_in @buyer_user
    visit dashboard_path
    
    # Verify matches section appears
    assert_text "Vaše zhody"
    assert_text "Zhody: 1"
    
    # Verify match details for buyer
    within(".bg-orange-50") do
      assert_text @apple.name
      assert_text "🛒 Chcete kúpiť"
      assert_text "#{@seller_user.name} predáva"
      assert_text "Váš záujem: #{buy_interest.name}"
      assert_text "Ich záujem: #{sell_interest.name}"
      assert_text @seller_user.name
    end
    
    # Sign out and check seller's dashboard
    sign_out @buyer_user
    sign_in @seller_user
    visit dashboard_path
    
    # Verify matches section appears for seller
    assert_text "Vaše zhody"
    assert_text "Zhody: 1"
    
    # Verify match details for seller
    within(".bg-orange-50") do
      assert_text @apple.name
      assert_text "💰 Chcete predať"
      assert_text "#{@buyer_user.name} kupuje"
      assert_text "Váš záujem: #{sell_interest.name}"
      assert_text "Ich záujem: #{buy_interest.name}"
      assert_text @buyer_user.name
    end
  end

  test "does not create duplicate matches" do
    # Clear any existing data that might interfere
    InterestMatch.destroy_all
    Interest.destroy_all
    
    # Create first interest
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Prvý nákupný záujem",
      interest_type: :buy
    )
    
    perform_enqueued_jobs
    assert_equal 0, InterestMatch.count, "No matches should exist with only one interest"
    
    # Create second interest (should create match)
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Prvý predajný záujem",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    # Verify one match exists
    assert_equal 1, InterestMatch.count, "Should have exactly 1 match after creating opposite interests"
    
    # Create another sell interest for same user and food
    sell_interest2 = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Druhý predajný záujem",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    # Should create another match since it's a different interest
    assert_equal 2, InterestMatch.count, "Should have 2 matches: one for each sell interest paired with the buy interest"
    
    # But if we try to manually create the same match, it should fail
    duplicate_match = InterestMatch.new(
      buyer_interest: buy_interest,
      seller_interest: sell_interest,
      matched_at: Time.current,
      status: :active
    )
    
    assert_not duplicate_match.valid?
    assert_includes duplicate_match.errors[:buyer_interest_id], "has already been taken"
  end

  test "does not match interests from the same user" do
    # Clear any existing data that might interfere
    InterestMatch.destroy_all
    Interest.destroy_all
    
    # Create buy and sell interests for the same user
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    sell_interest = Interest.create!(
      user: @buyer_user,  # Same user!
      food: @apple,
      name: "Predám jablká",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    # Should not create any matches
    assert_equal 0, InterestMatch.count
  end

  test "only matches interests for the same food" do
    # Clear any existing data that might interfere
    InterestMatch.destroy_all
    Interest.destroy_all
    
    @tomato = foods(:tomato)
    
    # Create buy interest for apple
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    # Create sell interest for tomato (different food)
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @tomato,
      name: "Predám paradajky",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    # Should not create any matches
    assert_equal 0, InterestMatch.count
  end

  test "only matches interests within travel radius" do
    # Clear any existing data that might interfere
    InterestMatch.destroy_all
    Interest.destroy_all
    
    # Set location for buyer user (Bratislava)
    @buyer_user.update!(
      address: "Bratislava, Slovakia",
      latitude: 48.1486,
      longitude: 17.1077,
      travel_radius: 50
    )
    
    # Set location for seller user (Prague, ~300km away - definitely outside radius)
    @seller_user.update!(
      address: "Prague, Czech Republic", 
      latitude: 50.0755,
      longitude: 14.4378,
      travel_radius: 30
    )
    
    # Create buy interest
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    # Create sell interest (should NOT match because Vienna is outside seller's 30km radius)
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Predám jablká",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    # Should not create any matches due to distance
    assert_equal 0, InterestMatch.count, "Should not match interests outside travel radius"
    
    # Now increase both users' travel radius to include each other
    @buyer_user.update!(travel_radius: 350)
    @seller_user.update!(travel_radius: 350)
    
    # Create another sell interest (should match now)
    sell_interest2 = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Predám jablká - väčší radius",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    # Should create a match now
    assert_equal 1, InterestMatch.count, "Should match interests within travel radius"
  end

  test "displays distance information in matches" do
    # Clear any existing data
    InterestMatch.destroy_all
    Interest.destroy_all
    
    # Set locations for users
    @buyer_user.update!(
      address: "Bratislava, Slovakia",
      latitude: 48.1486,
      longitude: 17.1077,
      travel_radius: 100
    )
    
    @seller_user.update!(
      address: "Košice, Slovakia",
      latitude: 48.7164,
      longitude: 21.2611,
      travel_radius: 400
    )
    
    # Create interests and match
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Predám jablká",
      interest_type: :sell
    )
    
    perform_enqueued_jobs
    
    InterestMatch.create!(
      buyer_interest: buy_interest,
      seller_interest: sell_interest,
      matched_at: Time.current,
      status: :active
    )
    
    # Check buyer's dashboard shows distance
    sign_in @buyer_user
    visit dashboard_path
    
    within(".bg-orange-50") do
      assert_text "📍 Vzdialenosť:"
      # Distance between Bratislava and Košice is approximately 354km
      assert_text "km"
    end
  end

  test "contact information is displayed in matches" do
    # Create interests and match
    buy_interest = Interest.create!(
      user: @buyer_user,
      food: @apple,
      name: "Chcem kúpiť jablká",
      interest_type: :buy
    )
    
    sell_interest = Interest.create!(
      user: @seller_user,
      food: @apple,
      name: "Predám jablká",
      interest_type: :sell
    )
    
    InterestMatch.create!(
      buyer_interest: buy_interest,
      seller_interest: sell_interest,
      matched_at: Time.current,
      status: :active
    )
    
    # View as buyer to see seller's contact info
    sign_in @buyer_user
    visit dashboard_path
    
    within(".bg-orange-50") do
      # Should see seller's name
      assert_text @seller_user.name
      
      # Should see contact info if available
      if @seller_user.phone.present?
        assert_text "📞"
        assert_text @seller_user.phone
      end
      if @seller_user.email.present?
        assert_text "✉️"
        assert_text @seller_user.email
      end
    end
  end
end