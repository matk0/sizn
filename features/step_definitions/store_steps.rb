# Store management step definitions

Given('I do not have a store') do
  # Ensure clean state
  Store.where(user: @user).destroy_all if @user
  @user.reload if @user
end

Given('I have a store named {string}') do |store_name|
  @store = Store.create!(
    user: @user,
    name: store_name,
    description: 'Test store description',
    phone: '+421900123456',
    address: 'Test Address, Bratislava',
    latitude: 48.1486,
    longitude: 17.1077,
    is_active: true
  )
end

Given('my store has the following items:') do |table|
  table.hashes.each do |row|
    food = Food.find_by!(name: row['Product'])
    StoreItem.create!(
      store: @store,
      food: food,
      quantity: row['Quantity'],
      unit_price: row['Price'],
      price_unit: row['Unit'].downcase.gsub('/', '_'),
      is_available: true
    )
  end
end

Given('my store is active') do
  @store.update!(is_active: true)
end

Given('my store is inactive') do
  @store.update!(is_active: false)
end

When('I activate my store') do
  click_on 'Aktivovať e-stánok'
end

When('I deactivate my store') do
  click_on 'Deaktivovať e-stánok'
end

When('I add a product to my store') do
  click_on 'Pridať produkt'
end

When('I edit the product {string}') do |product_name|
  within('.store-items') do
    # Find the row with the product and click edit
    product_row = find('tr', text: product_name)
    within(product_row) do
      click_on 'Upraviť'
    end
  end
end

When('I remove the product {string}') do |product_name|
  within('.store-items') do
    # Find the row with the product and click remove
    product_row = find('tr', text: product_name)
    within(product_row) do
      click_on 'Odstrániť'
    end
  end
end

When('I confirm the removal') do
  # Handle confirmation dialog
  page.driver.browser.switch_to.alert.accept
end

Then('I should see my store name {string}') do |store_name|
  assert page.has_content?(store_name)
end

Then('I should see the product {string} in my inventory') do |product_name|
  within('.store-items') do
    assert page.has_content?(product_name)
  end
end

Then('I should not see the product {string} in my inventory') do |product_name|
  within('.store-items') do
    assert_not page.has_content?(product_name)
  end
end

Then('I should see the store address') do
  assert page.has_content?(@store.address)
end

Then('I should see the store phone number') do
  assert page.has_content?(@store.phone)
end

Then('I should see the store is active') do
  assert page.has_content?('E-stánok je aktívny')
end

Then('I should see the store is inactive') do
  assert page.has_content?('E-stánok je neaktívny')
end

Then('I should see product management options') do
  assert page.has_link?('Pridať produkt')
  assert page.has_link?('Spravovať produkty')
end

Then('I should see {string} with price {string}') do |product_name, price|
  within('.store-items') do
    product_row = find('tr', text: product_name)
    within(product_row) do
      assert page.has_content?(price)
    end
  end
end

Then('I should see {string} with quantity {string}') do |product_name, quantity|
  within('.store-items') do
    product_row = find('tr', text: product_name)
    within(product_row) do
      assert page.has_content?(quantity)
    end
  end
end

When('I set the store coordinates to {string}') do |coordinates|
  lat, lng = coordinates.split(', ')
  page.execute_script(<<~JS)
    document.querySelectorAll('input[name="store[latitude]"]').forEach(function(field) {
      field.value = '#{lat}';
    });
    document.querySelectorAll('input[name="store[longitude]"]').forEach(function(field) {
      field.value = '#{lng}';
    });
  JS
end

Then('I should not have a store') do
  assert_nil Store.find_by(user: @user)
end