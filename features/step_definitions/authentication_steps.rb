# Authentication step definitions

Given('I am signed in as a user') do
  # Clean up any existing user with this email
  User.where(email: 'test@example.com').destroy_all
  
  @user = User.create!(
    email: 'test@example.com',
    password: 'password123',
    password_confirmation: 'password123',
    name: 'Test User',
    gdpr_consent: true,
    travel_radius: 20
  )
  
  # Sign in through the web interface
  visit new_user_session_path
  dismiss_cookie_banner
  fill_in 'user_email', with: @user.email
  fill_in 'user_password', with: 'password123'
  click_button 'Prihlásiť'
  
  # Wait for successful login
  assert page.has_content?(@user.name, wait: 10)
end

Given('I am signed in as a regular user') do
  step 'I am signed in as a user'
end

Given('I am signed in as a seller') do
  step 'I am signed in as a user'
  @store = Store.create!(
    user: @user,
    name: 'Test Store',
    description: 'Test description',
    phone: '+421900123456',
    address: 'Test Address, Bratislava',
    latitude: 48.1486,
    longitude: 17.1077,
    is_active: true
  )
end

Given('I am signed in as {string}') do |email|
  # Clean up any existing user with this email
  User.where(email: email).destroy_all
  
  @user = User.create!(
    email: email,
    password: 'password123',
    password_confirmation: 'password123',
    name: 'Test User',
    gdpr_consent: true,
    travel_radius: 20
  )
  
  # Sign in through the web interface
  visit new_user_session_path
  dismiss_cookie_banner
  fill_in 'user_email', with: @user.email
  fill_in 'user_password', with: 'password123'
  click_button 'Prihlásiť'
  
  # Wait for successful login
  assert page.has_content?(@user.name, wait: 10)
end

Given('I am not signed in') do
  # No action needed, just ensures clean state
end

Given('there is a user {string} with location {string}') do |email, location|
  # Clean up any existing user with this email
  User.where(email: email).destroy_all
  
  User.create!(
    email: email,
    password: 'password123',
    password_confirmation: 'password123',
    name: 'Test User',
    gdpr_consent: true,
    travel_radius: 20,
    address: location,
    latitude: location == 'Bratislava' ? 48.1486 : 48.3774,
    longitude: location == 'Bratislava' ? 17.1077 : 17.5880
  )
end

When('I sign out') do
  if @user
    # Find and click logout link/button
    visit root_path
    if page.has_link?('Odhlásiť')
      click_link 'Odhlásiť'
    elsif page.has_button?('Odhlásiť')
      click_button 'Odhlásiť'
    end
  end
end