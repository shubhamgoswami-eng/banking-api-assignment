Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication
  post "/login", to: "auth#login"

  # Account endpoints (require Authorization header)
  get  "/accounts/balance", to: "accounts#balance"
  post "/accounts/deposit", to: "accounts#deposit"
end
