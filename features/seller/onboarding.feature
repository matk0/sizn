@seller @javascript
Feature: Seller Onboarding
  As a user who wants to sell products
  I want to create an e-store
  So I can list my products for sale

  Background:
    Given I am signed in as a regular user
    And I do not have a store
    And there is a food item "Jablko"
    And there is a food item "Mrkva"
    
  Scenario: Non-seller user sees seller onboarding section in dashboard
    When I visit the "dashboard" page
    Then I should see "Začnite predávať!"
    And I should see "Máte vlastnú úrodu, záhradu alebo farmu?"
    And I should see "Vytvorte si e-stánok a začnite predávať svoje produkty"
    And I should see a "Vytvoriť e-stánok" link
    
  Scenario: Seller user does not see onboarding section
    Given I have a store named "Test Store"
    When I visit the "dashboard" page
    Then I should not see "Začnite predávať!"
    And I should not see "Vytvoriť e-stánok"
    And I should see "Môj e-stánok: Test Store"
    
  Scenario: Complete seller onboarding flow from dashboard to success
    When I visit the "dashboard" page
    And I click "Vytvoriť e-stánok"
    Then I should see "Vytvoriť e-stánok"
    When I fill in the store details:
      | Názov predajne | Bio Farma Nováková                                              |
      | Popis          | Rodinná bio farma s čerstvým ovocím a zeleninou z vlastného pestovania |
      | Telefón        | +421905123456                                                   |
    And I fill in "store[address]" with "Hlavná 123, Trnava"
    And I set the store coordinates to "48.3774, 17.5880"
    And I click "Vytvoriť e-stánok"
    Then I should see "Gratulujeme! 🎉"
    And I should see "Váš e-stánok Bio Farma Nováková bol úspešne vytvorený!"
    And I should see "Ďalšie kroky"
    And I should see a "Pridať produkt" link
    And I should see a "Zobraziť e-stánok" link
    And I should see a "Ísť na dashboard" link
    
  Scenario: Store creation fails with invalid data
    When I visit the new store page
    And I click "Vytvoriť e-stánok"
    Then I should be on the new store page
    And I should not have a store
    
  Scenario: Store creation requires authentication
    When I sign out
    And I visit the new store page
    Then I should be on the "login" page
    
  Scenario: User cannot create multiple stores
    Given I have a store named "First Store"
    When I visit the new store page
    Then I should be on the store page
    And I should see "Už máte vytvorený e-stánok"
    
  Scenario: Success page allows navigation to key actions
    Given I have a store named "Test Store"
    When I visit the store success page
    And I click "Pridať produkt"
    Then I should be on the new store item page
    
  Scenario: Success page navigation to store view
    Given I have a store named "Test Store"
    When I visit the store success page
    And I click "Zobraziť e-stánok"
    Then I should be on the store page
    
  Scenario: Success page navigation to dashboard
    Given I have a store named "Test Store"
    When I visit the store success page
    And I click "Ísť na dashboard"
    Then I should be on the "dashboard" page