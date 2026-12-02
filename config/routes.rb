Rails.application.routes.draw do
  # The health check answers without touching the database.
  get "up" => "rails/health#show", as: :rails_health_check

  root "entries#index"
  post "entries", to: "entries#create"
end
