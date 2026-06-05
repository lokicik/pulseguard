Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboards#show"

  get "/sign_up", to: "users#new", as: :sign_up
  post "/sign_up", to: "users#create"
  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  resource :dashboard, only: :show, controller: :dashboards

  resources :projects do
    resources :monitors do
      post :run_check, on: :member
      patch :pause, on: :member
      patch :resume, on: :member
    end
  end

  get "/status/:token", to: "status_pages#show", as: :status_page
end
