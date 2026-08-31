source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.3"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Use the database-backed adapters for Rails.cache and Active Job
gem "solid_cache"
gem "solid_queue"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

# CORS handling — required because the React SPA runs on a different origin than this API
gem "rack-cors"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false

  # RSpec for BDD-style testing — preferred over Minitest for its expressive matchers and
  # clear separation between unit (model) and integration (request) specs
  gem "rspec-rails", "~> 7.0"

  # FactoryBot for test data — keeps specs readable without maintaining raw fixture files
  gem "factory_bot_rails", "~> 6.4"

  # Faker for realistic test data generation
  gem "faker", "~> 3.8"

  # WebMock to stub external HTTP calls (ZenQuotes) so tests never hit real APIs
  gem "webmock", "~> 3.23"

  # SimpleCov for code coverage reporting — generates an HTML report in coverage/
  gem "simplecov", require: false
end
