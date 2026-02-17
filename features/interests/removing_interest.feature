@interests @javascript
Feature: Removing Interests
  As a user with interests
  I want to remove my interests
  So I can clean up my interest list

  Background:
    Given I am signed in as a user
    And there is a food item "Jablko"
    
  Scenario: User can remove their buy interest
    Given I have a buy interest in "Jablko"
    When I visit the "dashboard" page
    And I remove my interest in "Jablko"
    And I confirm the interest removal
    Then I should not see my interest in "Jablko"
    
  Scenario: User can remove their sell interest
    Given I have a sell interest in "Jablko"
    When I visit the "dashboard" page
    And I remove my interest in "Jablko"
    And I confirm the interest removal
    Then I should not see my interest in "Jablko"