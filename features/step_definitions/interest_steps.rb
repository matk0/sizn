# Interest management step definitions

When('I express interest in buying {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  visit food_path(food)
  click_on 'Chcem Kúpiť'
  within('[data-modal-url-target="content"]') do
    fill_in 'interest[name]', with: 'Mám záujem o tento produkt'
    click_button 'Vytvoriť záujem'
  end
end

When('I express interest in selling {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  visit food_path(food)
  click_on 'Chcem Predať'
  within('[data-modal-url-target="content"]') do
    fill_in 'interest[name]', with: 'Mám tento produkt na predaj'
    click_button 'Vytvoriť záujem'
  end
end

Given('I have expressed interest in {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  Interest.create!(
    user: @user,
    food: food,
    interest_type: 'buy',
    name: 'Test interest'
  )
end

Given('I have a buy interest in {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  Interest.create!(
    user: @user,
    food: food,
    interest_type: 'buy',
    name: 'Test buy interest'
  )
end

Given('I have a sell interest in {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  Interest.create!(
    user: @user,
    food: food,
    interest_type: 'sell',
    name: 'Test sell interest'
  )
end

Given('{string} has a sell interest in {string}') do |user_email, food_name|
  user = User.find_by!(email: user_email)
  food = Food.find_by!(name: food_name)
  Interest.create!(
    user: user,
    food: food,
    interest_type: 'sell',
    name: 'Test sell interest'
  )
end

Given('{string} has a buy interest in {string}') do |user_email, food_name|
  user = User.find_by!(email: user_email)
  food = Food.find_by!(name: food_name)
  Interest.create!(
    user: user,
    food: food,
    interest_type: 'buy',
    name: 'Test buy interest'
  )
end

When('I remove my interest in {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  interest = Interest.find_by!(user: @user, food: food)
  
  visit dashboard_path
  within('.interest-item', text: food_name) do
    click_on 'Odstrániť'
  end
end

When('I confirm the interest removal') do
  # Handle confirmation dialog if present
  if page.has_css?('.modal', visible: true)
    within('.modal') do
      click_button 'Potvrdiť'
    end
  else
    # Or just confirm JavaScript alert
    page.driver.browser.switch_to.alert.accept
  end
end

Then('I should see {int} buy interests') do |count|
  within('.buy-interests') do
    assert page.has_css?('.interest-item', count: count)
  end
end

Then('I should see {int} sell interests') do |count|
  within('.sell-interests') do
    assert page.has_css?('.interest-item', count: count)
  end
end

Then('I should see my interest in {string}') do |food_name|
  assert page.has_content?(food_name)
end

Then('I should not see my interest in {string}') do |food_name|
  assert_not page.has_content?(food_name)
end

Then('I should see a match with {string}') do |user_email|
  within('.matches') do
    assert page.has_content?(user_email)
  end
end

Then('I should see {int} matches') do |count|
  within('.matches') do
    assert page.has_css?('.match-item', count: count)
  end
end

Then('I should see interest statistics') do
  assert page.has_content?('Nákupné záujmy')
  assert page.has_content?('Predajné záujmy')
end

When('I create a buy interest for {string} with description {string}') do |food_name, description|
  food = Food.find_by!(name: food_name)
  visit food_path(food)
  click_on 'Chcem Kúpiť'
  within('[data-modal-url-target="content"]') do
    fill_in 'interest[name]', with: description
    click_button 'Vytvoriť záujem'
  end
end

When('I create a sell interest for {string} with description {string}') do |food_name, description|
  food = Food.find_by!(name: food_name)
  visit food_path(food)
  click_on 'Chcem Predať'
  within('[data-modal-url-target="content"]') do
    fill_in 'interest[name]', with: description
    click_button 'Vytvoriť záujem'
  end
end

Then('I should have a sell interest for {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  interest = Interest.find_by(user: @user, food: food, interest_type: 'sell')
  assert interest.present?
end

Then('I should not have a sell interest for {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  interest = Interest.find_by(user: @user, food: food, interest_type: 'sell')
  assert interest.nil?
end

Then('I should have a buy interest for {string}') do |food_name|
  food = Food.find_by!(name: food_name)
  interest = Interest.find_by(user: @user, food: food, interest_type: 'buy')
  assert interest.present?
end

Then('I should see my sell interest in the sellers section') do
  within('.bg-white.rounded-lg.shadow-sm.p-6', text: "Predajcovia") do
    assert page.has_content?(@user.name)
  end
end

When('I click {string} in the sellers section') do |button_text|
  within('.bg-white.rounded-lg.shadow-sm.p-6', text: "Predajcovia") do
    within('div.flex.items-center.space-x-3', text: @user.name) do
      click_button button_text
    end
  end
end