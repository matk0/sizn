require "application_system_test_case"

class ProfileTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    sign_in @user
  end

  test "user can access profile from navigation" do
    visit root_path
    
    # On mobile, we need to first open the mobile menu
    if page.has_css?('button[data-mobile-menu-target="openButton"]', visible: true)
      find('button[data-mobile-menu-target="openButton"]').click
    end
    
    # Click on user name in navigation
    click_link @user.name
    
    # Should be on profile page
    assert_current_path profile_path
    assert_text "Môj profil"
    assert_text @user.name
    assert_text @user.email
  end

  test "profile page displays user information correctly" do
    visit profile_path
    
    # Check all user information is displayed
    assert_text "Môj profil"
    assert_text @user.name
    assert_text @user.email
    assert_text @user.phone if @user.phone.present?
    assert_text @user.address if @user.address.present?
    assert_text @user.travel_radius.present? ? "#{@user.travel_radius} km" : "Nezadané"
    
    # Check statistics
    assert_text "Celkové záujmy"
    assert_text "Nákupné záujmy"
    assert_text "Predajné záujmy"
    assert_text "Aktívne zhody"
    
    # Check GDPR information
    assert_text "Súhlas udelený"
    assert_text @user.gdpr_consent_date.strftime("%d.%m.%Y")
    
    # Check navigation buttons
    assert_link "Upraviť profil"
    assert_link "Dashboard"
  end

  test "user can edit profile information" do
    visit profile_path
    
    click_link "Upraviť profil"
    
    # Should be on edit profile page
    assert_current_path edit_profile_path
    assert_text "Upraviť profil"
    
    # Update user information
    fill_in "Meno", with: "Updated Name"
    fill_in "Telefón", with: "+421999888777"
    fill_in "Maximálna vzdialenosť", with: "75"
    
    click_button "Uložiť zmeny"
    
    # Should redirect to profile page with success message
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný"
    
    # Check updated information
    assert_text "Updated Name"
    assert_text "+421999888777"
    assert_text "75 km"
  end

  test "user can update marketing consent" do
    visit edit_profile_path
    
    # Toggle marketing consent
    original_consent = @user.marketing_consent
    
    if original_consent
      uncheck "Marketingová komunikácia"
    else
      check "Marketingová komunikácia"
    end
    
    click_button "Uložiť zmeny"
    
    # Should redirect to profile page
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný"
    
    # Check consent was updated
    @user.reload
    assert_not_equal original_consent, @user.marketing_consent
  end

  test "profile edit form allows blank optional fields" do
    visit edit_profile_path
    
    # Clear optional fields
    fill_in "Meno", with: ""
    fill_in "Telefón", with: ""
    fill_in "Maximálna vzdialenosť", with: ""
    
    click_button "Uložiť zmeny"
    
    # Should successfully update without validation errors
    assert_current_path profile_path
    assert_text "Profil bol úspešne aktualizovaný"
  end

  test "profile page shows quick action links" do
    visit profile_path
    
    # Check all quick action links are present
    assert_link "Zmeniť heslo"
    assert_link "GDPR nastavenia"
    assert_link "Prehliadať potraviny"
    assert_link "Môj dashboard"
    
    # Test dashboard link
    click_link "Môj dashboard"
    assert_current_path dashboard_path
  end

  test "profile page shows user statistics" do
    # Create some test interests
    apple = foods(:apple)
    
    buy_interest = Interest.create!(
      user: @user,
      food: apple,
      name: "Test buy interest",
      interest_type: :buy
    )
    
    sell_interest = Interest.create!(
      user: @user,
      food: apple,
      name: "Test sell interest",
      interest_type: :sell
    )
    
    visit profile_path
    
    # Check statistics are updated (user has 1 fixture buy + 1 test buy + 1 test sell = 3 total)
    within "div.bg-blue-50", match: :first do
      assert_text "3"  # Total interests
    end
    
    within "div.bg-green-50", match: :first do
      assert_text "2"  # Buy interests (1 fixture + 1 test)
    end
    
    within "div.bg-purple-50", match: :first do
      assert_text "1"  # Sell interests
    end
  end

  test "unauthenticated user cannot access profile" do
    sign_out @user
    
    visit profile_path
    
    # Should redirect to login
    assert_current_path new_user_session_path
  end

  test "profile edit cancel button works" do
    visit edit_profile_path
    
    click_link "Zrušiť"
    
    # Should redirect to profile page
    assert_current_path profile_path
  end

  test "profile edit back button works" do
    visit edit_profile_path
    
    click_link "Späť na profil"
    
    # Should redirect to profile page
    assert_current_path profile_path
  end
end