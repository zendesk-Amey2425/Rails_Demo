Rails.application.routes.draw do
  # Health check for load balancers / uptime monitors
  get "up" => "rails/health#show", as: :rails_health_check

  # API is versioned under /api/v1 so we can evolve endpoints without breaking
  # existing frontend deployments that pin to v1
  namespace :api do
    namespace :v1 do
      resources :tasks, only: [:index, :create, :update, :destroy]

      get "stats",         to: "stats#show"
      get "quotes/random", to: "quotes#random"
    end
  end
end
