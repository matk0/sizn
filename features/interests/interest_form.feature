@interests @javascript
Feature: Interest Form Modal
  As a user
  I want to use the interest form modal
  So I can express my interests in buying or selling

  Background:
    Given I am signed in as a user
    And there is a food item "Jablko"
    
  Scenario: Buy interest form modal opens and submits
    When I visit the food "Jablko" page
    And I click "Chcem Kúpiť"
    Then the interest modal should be visible
    And I should see "Záujem o Jablko" in the modal
    And the modal should contain a form
    When I fill in the modal form with:
      | interest[description] | Chcem kúpiť 5kg jabĺk |
    And I submit the modal form
    Then I should see "Váš záujem bol úspešne zaznamenaný"
    And I should have a buy interest for "Jablko"
    
  Scenario: Sell interest form modal opens and submits
    When I visit the food "Jablko" page
    And I click "Chcem Predať"
    Then the interest modal should be visible
    And I should see "Predaj Jablko" in the modal
    And the modal should contain a form
    When I click "Potvrdiť predaj"
    Then I should see "Váš záujem bol úspešne zaznamenaný"
    And I should have a sell interest for "Jablko"