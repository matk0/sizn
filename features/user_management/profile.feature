@user_management @javascript
Feature: User Profile Management
  As a signed-in user
  I want to manage my profile
  So I can update my information and preferences

  Background:
    Given I am signed in as a user
    And there is a food item "Jablko"
    
  Scenario: Access profile from navigation
    When I visit the "home" page
    And I click my name in the navigation
    Then I should be on the "profile" page
    And I should see "Môj profil"
    And I should see my name
    And I should see my email
    
  Scenario: Profile page displays user information correctly
    When I visit the "profile" page
    Then I should see "Môj profil"
    And I should see my name
    And I should see my email
    And I should see "Celkové záujmy"
    And I should see "Nákupné záujmy"
    And I should see "Predajné záujmy"
    And I should see "Aktívne zhody"
    And I should see "Súhlas udelený"
    And I should see a "Upraviť profil" link
    And I should see a "Dashboard" link
    
  Scenario: User can edit profile information
    When I visit the "profile" page
    And I click "Upraviť profil"
    Then I should be on the edit profile page
    And I should see "Upraviť profil"
    When I fill in the following:
      | Meno                    | Updated Name    |
      | Telefón                 | +421999888777   |
      | Maximálna vzdialenosť   | 75              |
    And I click "Uložiť zmeny"
    Then I should be on the "profile" page
    And I should see "Profil bol úspešne aktualizovaný"
    And I should see "Updated Name"
    And I should see "+421999888777"
    And I should see "75 km"
    
  Scenario: User can update marketing consent
    When I visit the edit profile page
    And I check "Marketingová komunikácia"
    And I click "Uložiť zmeny"
    Then I should be on the "profile" page
    And I should see "Profil bol úspešne aktualizovaný"
    
  Scenario: Profile edit form allows blank optional fields
    When I visit the edit profile page
    And I fill in the following:
      | Meno                    |         |
      | Telefón                 |         |
      | Maximálna vzdialenosť   |         |
    And I click "Uložiť zmeny"
    Then I should be on the "profile" page
    And I should see "Profil bol úspešne aktualizovaný"
    
  Scenario: Profile page shows quick action links
    When I visit the "profile" page
    Then I should see a "Zmeniť heslo" link
    And I should see a "GDPR nastavenia" link
    And I should see a "Prehliadať potraviny" link
    And I should see a "Môj dashboard" link
    When I click "Môj dashboard"
    Then I should be on the "dashboard" page
    
  Scenario: Profile page shows user statistics with interests
    Given I have a buy interest in "Jablko"
    And I have a sell interest in "Jablko"
    When I visit the "profile" page
    Then I should see interest statistics
    
  Scenario: Unauthenticated user cannot access profile
    When I sign out
    And I visit the "profile" page
    Then I should be on the "login" page
    
  Scenario: Profile edit cancel button works
    When I visit the edit profile page
    And I click "Zrušiť"
    Then I should be on the "profile" page
    
  Scenario: Profile edit back button works
    When I visit the edit profile page
    And I click "Späť na profil"
    Then I should be on the "profile" page