@ui @javascript
Feature: Modal Interactions
  As a user
  I want to interact with modals
  So I can perform actions without full page reloads

  Background:
    Given I am signed in as a user
    And there is a food item "Jablko"
    
  Scenario: Modal opens and closes properly
    When I visit the food "Jablko" page
    Then the interest modal should be hidden
    When I click "Chcem Kúpiť"
    Then the interest modal should be visible
    And the URL should change to the modal URL
    When I close the modal
    Then the interest modal should be hidden
    And the URL should return to the food page
    
  Scenario: Modal handles browser back button
    When I visit the food "Jablko" page
    And I click "Chcem Kúpiť"
    Then the interest modal should be visible
    When I go back
    Then the interest modal should be hidden
    And I should be on the food "Jablko" page
    
  Scenario: Modal URLs are navigatable and shareable
    When I visit the food "Jablko" page
    And I click "Chcem Kúpiť"
    Then the interest modal should be visible
    And the URL should change to the modal URL
    When I close the modal
    Then the interest modal should be hidden
    And the URL should return to the food page
    When I visit the modal URL directly
    Then the interest modal should be visible
    And I should see "Záujem o Jablko" in the modal
    
  Scenario: Modal responds to Escape key
    When I visit the food "Jablko" page
    And I click "Chcem Kúpiť"
    Then the interest modal should be visible
    When I press the Escape key
    Then the interest modal should be hidden
    
  Scenario: Modal can be closed by clicking outside
    When I visit the food "Jablko" page
    And I click "Chcem Kúpiť"
    Then the interest modal should be visible
    When I close the modal by clicking outside
    Then the interest modal should be hidden