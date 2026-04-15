require "spec_helper"
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
abort("The Rails environment is running in production mode!") if Rails.env.production?
require "rspec/rails"
require "webmock/rspec"

# Auto-require all support files (factories, shared contexts, etc.)
Rails.root.glob("spec/support/**/*.rb").sort_by(&:to_s).each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.fixture_paths = [Rails.root.join("spec/fixtures")]

  # Wrap each test in a DB transaction and roll back after — keeps tests isolated
  # and fast without needing a database cleaner gem
  config.use_transactional_fixtures = true

  # Infer spec type from directory so we don't need `type: :model` on every file
  config.infer_spec_type_from_file_location!

  config.filter_rails_from_backtrace!

  # FactoryBot methods (create, build, etc.) available without namespace prefix
  config.include FactoryBot::Syntax::Methods
end

# Block all outbound HTTP in tests by default — any spec that needs external
# calls must explicitly stub them. This prevents flaky tests from real API issues.
WebMock.disable_net_connect!(allow_localhost: true)
