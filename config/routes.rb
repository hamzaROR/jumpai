# config/routes.rb
Rails.application.routes.draw do
  root "home#index"

  # Devise with Omniauth
  devise_for :users, controllers: { omniauth_callbacks: "users/omniauth_callbacks" }

  post "fetch_data", to: "data_fetcher#fetch"

  # HubSpot connect
  get "hubspot/connect", to: "hubspot_oauth#connect", as: :hubspot_connect
  get "hubspot/callback", to: "hubspot_oauth#callback", as: :hubspot_callback

  post "tools/google_calendar_event", to: "tools#create_google_event"
  post "tools/hubspot_task", to: "tools#create_hubspot_task"

  # Chat
  resources :chats, only: [:index, :create]
end
