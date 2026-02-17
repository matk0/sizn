@interests @matching
Feature: Interest Matching
  As a user with interests
  I want to see matches with opposite interests
  So I can connect with potential buyers/sellers

  Background:
    Given there is a food item "Jablko"
    And there is a food item "Paradajka"
    And there is a user "buyer@example.com" with location "Bratislava"
    And there is a user "seller@example.com" with location "Košice"
    
  Scenario: Automatically creates matches when opposite interests are created
    Given I am signed in as "buyer@example.com"
    And I have a buy interest in "Jablko"
    And "seller@example.com" has a sell interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "Vaše zhody"
    And I should see "Zhody: 1"
    
  Scenario: Displays matches in user dashboard for buyer
    Given I am signed in as "buyer@example.com"
    And I have a buy interest in "Jablko"
    And "seller@example.com" has a sell interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "Vaše zhody"
    And I should see "Zhody: 1"
    And I should see "🛒 Chcete kúpiť"
    And I should see "seller@example.com predáva"
    And I should see "Jablko"
    
  Scenario: Displays matches in user dashboard for seller
    Given I am signed in as "seller@example.com"
    And I have a sell interest in "Jablko"
    And "buyer@example.com" has a buy interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "Vaše zhody"
    And I should see "Zhody: 1"
    And I should see "💰 Chcete predať"
    And I should see "buyer@example.com kupuje"
    And I should see "Jablko"
    
  Scenario: Does not match interests from the same user
    Given I am signed in as "buyer@example.com"
    And I have a buy interest in "Jablko"
    And I have a sell interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "Zatiaľ nemáte žiadne zhody"
    
  Scenario: Only matches interests for the same food
    Given I am signed in as "buyer@example.com"
    And I have a buy interest in "Jablko"
    And "seller@example.com" has a sell interest in "Paradajka"
    When I visit the "dashboard" page
    Then I should see "Zatiaľ nemáte žiadne zhody"
    
  Scenario: Displays distance information in matches
    Given I am signed in as "buyer@example.com"
    And I have a buy interest in "Jablko"
    And "seller@example.com" has a sell interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "📍 Vzdialenosť:"
    And I should see "km"
    
  Scenario: Contact information is displayed in matches
    Given I am signed in as "buyer@example.com"
    And I have a buy interest in "Jablko"
    And "seller@example.com" has a sell interest in "Jablko"
    When I visit the "dashboard" page
    Then I should see "seller@example.com"
    And I should see "📞" or "✉️"