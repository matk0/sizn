# Common step definitions

Given('there is a food item {string}') do |food_name|
  Food.find_or_create_by!(name: food_name) do |food|
    food.kind = food_name.downcase.include?('jablk') ? 'fruit' : 'vegetable'
    food.harvest_months = [7, 8, 9]
    food.storage_months = [10, 11, 12]
  end
end

Given('there are the following food items:') do |table|
  table.hashes.each do |row|
    Food.find_or_create_by!(name: row['Name']) do |food|
      food.kind = row['Kind']
      food.harvest_months = row['Harvest Months'].split(',').map(&:to_i)
      food.storage_months = row['Storage Months'].split(',').map(&:to_i)
    end
  end
end

When('I wait for {int} seconds') do |seconds|
  sleep seconds
end

When('I wait for the page to load') do
  assert page.has_css?('body')
end

When('I pause') do
  puts "Pausing for debugging. Press Enter to continue..."
  STDIN.gets
end

Then('I should be redirected to {string}') do |path|
  assert_equal path, current_path
end

Then('the page should contain {string}') do |text|
  assert page.body.include?(text)
end

Then('the page should not contain {string}') do |text|
  assert_not page.body.include?(text)
end

Then('I should see the following text:') do |text|
  assert page.has_content?(text)
end

Then('I should see a field labeled {string}') do |label|
  assert page.has_field?(label)
end

Then('the {string} field should contain {string}') do |field, value|
  assert page.has_field?(field, with: value)
end

Then('the {string} field should be empty') do |field|
  assert page.has_field?(field, with: '')
end