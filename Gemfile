source "https://rubygems.org"

gem "rails", "~> 8.0.1"
gem "propshaft"
gem "sqlite3", ">= 2.1"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem 'tailwindcss-rails', '~> 4.2', '>= 4.2.3'
gem "jbuilder"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"
gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
  gem "capybara-screenshot"
  
  # Cucumber BDD testing framework
  gem "cucumber-rails", "~> 3.0", require: false
  gem "database_cleaner-active_record"
  gem "cucumber", "~> 9.0"
end

gem 'devise', '~> 4.9', '>= 4.9.4'
gem 'devise-i18n'
gem "hotwire-livereload", "~> 2.0", :group => :development
