@interests @javascript
Feature: Creating Sell Interests
  As a user with products to sell
  I want to express my selling interest
  So buyers can find my products

  Background:
    Given there is a food item "Jablko"
    
  Scenario: Food show page displays 'Chcem Predať' button for logged-in users
    Given I am signed in as a user
    When I visit the food "Jablko" page
    Then I should see "Chcem Kúpiť"
    And I should see "Chcem Predať"
    And I should see a "Chcem Predať" link
    
  Scenario: Clicking 'Chcem Predať' opens sell interest modal
    Given I am signed in as a user
    When I visit the food "Jablko" page
    And I click "Chcem Predať"
    Then the interest modal should be visible
    And I should see "Predaj Jablko" in the modal
    And I should see "Chcete ponúknuť na predaj produkt" in the modal
    
  Scenario: Submitting sell interest form creates sell interest and redirects to food page
    Given I am signed in as a user
    When I visit the food "Jablko" page
    And I click "Chcem Predať"
    Then the interest modal should be visible
    When I click "Potvrdiť predaj"
    Then I should be on the food "Jablko" page
    And I should have a sell interest for "Jablko"
    
  Scenario: Food show page displays separate Predajcovia list
    Given I am signed in as a user
    And I have a sell interest in "Jablko"
    When I visit the food "Jablko" page
    Then I should see "Záujemcovia"
    And I should see "Predajcovia"
    And I should see my sell interest in the sellers section
    
  Scenario: Food show page displays 'Chcem Predať' button for signed-out users
    When I visit the food "Jablko" page
    Then I should see "Chcem Kúpiť"
    And I should see "Chcem Predať"
    When I click "Chcem Predať"
    Then the interest modal should be visible
    And I should see "Predaj" in the modal
    And I should see "Pre ponúknutie produktu na predaj sa musíte prihlásiť" in the modal
    
  Scenario: Signed-out user can register and create sell interest
    When I visit the food "Jablko" page
    And I click "Chcem Predať"
    Then the interest modal should be visible
    When I fill in the modal form with:
      | user_email                  | seller@example.com     |
      | user_password              | password123            |
      | user_password_confirmation | password123            |
      | interest_name              | Predám 5kg bio jabĺk   |
    And I check "user_gdpr_consent"
    And I click "Registrovať a ponúknuť predaj"
    Then I should be on the "dashboard" page
    And I should see "Môj Dashboard"
    And I should have a sell interest for "Jablko"
    
  Scenario: User can remove their own sell interest
    Given I am signed in as a user
    And I have a sell interest in "Jablko"
    When I visit the food "Jablko" page
    And I click "Odstrániť" in the sellers section
    Then the interest modal should be visible
    When I click "Odstrániť záujem"
    Then I should see "Váš záujem bol úspešne odstránený!"
    And I should not have a sell interest for "Jablko"