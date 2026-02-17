@user_management @javascript
Feature: User Dashboard
  As a signed-in user
  I want to access my dashboard
  So I can view and manage my interests

  Background:
    Given I am signed in as a user
    And there is a food item "Jablko"
    And there is a food item "Mrkva"
    And there is a food item "Paradajka"
    
  Scenario: User can access dashboard when logged in
    When I visit the "dashboard" page
    Then I should see "Môj Dashboard"
    And I should be on the "dashboard" page
    
  Scenario: Dashboard shows user's buy interests
    Given I have a buy interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "Moje nákupné záujmy"
    And I should see "Jablko"
    And I should see a link to the food "Jablko" page
    
  Scenario: Dashboard shows user's sell interests
    Given I have a sell interest in "Mrkva"
    When I visit the "dashboard" page
    Then I should see "Moje predajné záujmy"
    And I should see "Mrkva"
    And I should see a link to the food "Mrkva" page
    
  Scenario: Dashboard shows empty state when no interests
    When I visit the "dashboard" page
    Then I should see "Zatiaľ nemáte žiadne nákupné záujmy"
    And I should see "Zatiaľ nemáte žiadne predajné záujmy"
    
  Scenario: Dashboard links to food detail pages
    Given I have a buy interest in "Jablko"
    When I visit the "dashboard" page
    And I click "Zobraz →" in the buy interests section
    Then I should be on the food "Jablko" page
    And I should see "Jablko"
    
  Scenario: Dashboard shows interest creation dates
    Given I have a buy interest in "Jablko"
    And I have a sell interest in "Mrkva"
    When I visit the "dashboard" page
    Then I should see "Vytvorené:"
    
  Scenario: Dashboard is accessible from navigation
    When I visit the "home" page
    And I click "Dashboard"
    Then I should be on the "dashboard" page
    
  Scenario: Unauthenticated user cannot access dashboard
    When I sign out
    And I visit the "dashboard" page
    Then I should be on the "login" page
    
  Scenario: Dashboard shows interest count summary
    Given I have a buy interest in "Jablko"
    And I have a sell interest in "Mrkva"
    When I visit the "dashboard" page
    Then I should see "Celkom: 2"
    And I should see "Nákup: 1"
    And I should see "Predaj: 1"