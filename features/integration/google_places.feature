@integration @javascript
Feature: Google Places Integration
  As a user
  I want to use Google Places autocomplete
  So I can easily enter my location

  Background:
    Given I am signed in as a user
    And I do not have a store
    
  Scenario: Google Places autocomplete works in store creation
    When I visit the new store page
    And I fill in "store[address]" with "Bratislava"
    And I wait for the autocomplete suggestions
    And I select the first suggestion
    Then the address field should be filled with location data
    
  Scenario: Store creation with Google Places coordinates
    When I visit the new store page
    And I fill in the store details:
      | Názov predajne | Test Store        |
      | Popis          | Test description  |
      | Telefón        | +421900123456     |
    And I fill in "store[address]" with "Bratislava"
    And I wait for the autocomplete suggestions
    And I select the first suggestion
    And I click "Vytvoriť e-stánok"
    Then I should see "Gratulujeme!"
    And my store should have coordinates