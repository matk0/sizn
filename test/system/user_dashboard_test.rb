require "application_system_test_case"

class UserDashboardTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
    @apple = foods(:apple)
    @carrot = foods(:carrot)
    @tomato = foods(:tomato)
    
    # Clear any existing interests for clean test setup
    @user.interests.destroy_all
    
    # Create some interests for the user
    @buy_interest = Interest.create!(
      user: @user,
      food: @apple,
      name: "Chcem kúpiť jablká na zimné uskladnenie",
      interest_type: "buy"
    )
    
    @sell_interest = Interest.create!(
      user: @user,
      food: @carrot,
      name: "Predám domácu mrkvu z vlastnej záhrady",
      interest_type: "sell"
    )
  end

  test "user can access dashboard when logged in" do
    sign_in @user
    
    visit dashboard_path
    
    assert_selector "h1", text: "Môj Dashboard"
    assert_current_path dashboard_path
  end

  test "dashboard shows user's buy interests" do
    sign_in @user
    
    visit dashboard_path
    
    # Should show buy interests section
    assert_selector "h2", text: "Moje nákupné záujmy"
    
    # Should show the buy interest
    assert_text "Chcem kúpiť jablká na zimné uskladnenie"
    assert_text @apple.name
    
    # Should show link to food detail
    assert_selector "a[href='#{food_path(@apple)}']"
  end

  test "dashboard shows user's sell interests" do
    sign_in @user
    
    visit dashboard_path
    
    # Should show sell interests section
    assert_selector "h2", text: "Moje predajné záujmy"
    
    # Should show the sell interest
    assert_text "Predám domácu mrkvu z vlastnej záhrady"
    assert_text @carrot.name
    
    # Should show link to food detail
    assert_selector "a[href='#{food_path(@carrot)}']"
  end

  test "dashboard shows empty state when no interests" do
    # Create a user with no interests
    user_without_interests = User.create!(
      name: "Test User",
      email: "test@example.com",
      password: "password123",
      gdpr_consent: true
    )
    
    sign_in user_without_interests
    
    visit dashboard_path
    
    # Should show empty state messages
    assert_text "Zatiaľ nemáte žiadne nákupné záujmy"
    assert_text "Zatiaľ nemáte žiadne predajné záujmy"
  end

  test "dashboard links to food detail pages" do
    sign_in @user
    
    visit dashboard_path
    
    # Click on the first "Zobraz →" link in the buy interests section
    within(".bg-green-50") do
      click_link "Zobraz →"
    end
    
    assert_current_path food_path(@apple)
    assert_selector "h1", text: @apple.name
  end

  test "dashboard shows interest creation dates" do
    sign_in @user
    
    visit dashboard_path
    
    # Should show when interests were created
    assert_text "Vytvorené:"
    assert_text @buy_interest.created_at.strftime("%d.%m.%Y")
    assert_text @sell_interest.created_at.strftime("%d.%m.%Y")
  end

  test "dashboard is accessible from navigation" do
    sign_in @user
    
    visit root_path
    
    # Should have dashboard link in navigation
    assert_selector "a[href='#{dashboard_path}']", text: "Dashboard"
    
    click_link "Dashboard"
    
    assert_current_path dashboard_path
  end

  test "unauthenticated user cannot access dashboard" do
    visit dashboard_path
    
    # Should redirect to login
    assert_current_path new_user_session_path
    assert_text "You need to sign in or sign up before continuing."
  end

  test "dashboard shows interest count summary" do
    sign_in @user
    
    visit dashboard_path
    
    # Should show summary of interests
    assert_text "Celkom: 2"
    assert_text "Nákup: 1"
    assert_text "Predaj: 1"
  end

  private

  def sign_in(user)
    # Set password directly on user for system tests
    user.update!(password: "password123", password_confirmation: "password123")
    
    visit new_user_session_path
    
    # Dismiss cookie banner that might interfere with the form
    dismiss_cookie_banner
    
    fill_in "user_email", with: user.email
    fill_in "user_password", with: "password123"
    click_button "Prihlásiť"
    
    # Wait for redirect to complete and verify user is signed in
    assert_text user.name, wait: 10
  end
end