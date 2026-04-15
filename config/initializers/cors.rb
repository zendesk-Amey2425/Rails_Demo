# CORS configuration — required because the React SPA (Vite dev server on :5173)
# and the Rails API (Puma on :3000) run on different origins.
#
# ALLOWED_ORIGINS env var should be set in production to the actual frontend domain.
# In development it defaults to the Vite dev server origin.
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(*ENV.fetch("ALLOWED_ORIGINS", "http://localhost:5173").split(","))

    resource "/api/*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      max_age: 3600 # Cache preflight responses for 1 hour to reduce OPTIONS requests
  end
end
