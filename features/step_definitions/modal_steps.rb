# Modal interaction step definitions

Then('the {string} modal should be hidden') do |modal_type|
  assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false)
end

Then('the interest modal should be hidden') do
  assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false)
end

Then('the {string} modal should be visible') do |modal_type|
  assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)')
end

Then('the interest modal should be visible') do
  assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)')
end

When('I close the modal') do
  within('[data-modal-url-target="dialog"]') do
    click_button 'Zavrieť'
  end
end

When('I close the modal with the close button') do
  within('[data-modal-url-target="dialog"]') do
    click_button 'Zavrieť'
  end
end

When('I close the modal by clicking outside') do
  # Click on the modal backdrop
  page.find('[data-modal-url-target="modal"]').click
end

When('I press the Escape key') do
  page.driver.browser.action.send_keys(:escape).perform
end

Then('I should see {string} in the modal') do |text|
  within('[data-modal-url-target="content"]') do
    assert page.has_content?(text)
  end
end

When('I wait for the modal to load') do
  assert page.has_css?('[data-modal-url-target="content"]', visible: true)
end

When('I wait for the modal to appear') do
  assert page.has_css?('[data-modal-url-target="modal"]:not(.hidden)', wait: 5)
end

When('I wait for the modal to disappear') do
  assert page.has_css?('[data-modal-url-target="modal"].hidden', visible: false, wait: 5)
end

When('I open the {string} modal') do |modal_type|
  # This would be used for programmatic modal opening
  page.execute_script("document.querySelector('[data-modal-url-target=\"modal\"]').classList.remove('hidden')")
end

Then('the modal should contain a form') do
  within('[data-modal-url-target="content"]') do
    assert page.has_css?('form')
  end
end

Then('the modal should have a close button') do
  within('[data-modal-url-target="dialog"]') do
    assert page.has_button?('Zavrieť')
  end
end

When('I fill in the modal form with:') do |table|
  within('[data-modal-url-target="content"]') do
    table.rows_hash.each do |field, value|
      fill_in field, with: value
    end
  end
end

When('I submit the modal form') do
  within('[data-modal-url-target="content"]') do
    find('input[type="submit"]').click
  end
end

When('I visit the modal URL directly') do
  # Store modal URL by creating the modal URL from current context
  food = Food.find_by!(name: "Jablko")
  visit new_food_interest_path(food)
  dismiss_cookie_banner
end