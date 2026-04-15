require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
# require "active_storage/engine"
require "action_controller/railtie"
# require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
# require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module TaskManagerBackend
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # API-only mode strips session/cookie/flash middleware — appropriate since the
    # React SPA handles all UI concerns and authenticates via tokens (when added)
    config.api_only = true

    # Structured request logging — inserted at the top of the middleware stack
    # so it captures total request time including all other middleware
    require_relative "../lib/middleware/request_logger"
    config.middleware.insert_before 0, Middleware::RequestLogger

    # Use UUIDs as primary keys globally — matches the frontend's existing UUID-based
    # task IDs and avoids sequential ID enumeration (minor security benefit)
    config.generators do |g|
      g.orm :active_record, primary_key_type: :uuid
    end
  end
end
