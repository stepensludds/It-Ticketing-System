Rails.application.routes.draw do
  namespace :admin do
    get "users/index"
    get "users/edit"
  end
  resources :tickets do
    resources :comments, only: [:create]
    member do
      patch :close
      patch :claim
      patch :assign_to_agent
      patch :unassign_agent
    end
  end
  
  resources :wikis
  devise_for :users, skip: [:registrations]
  as :user do
    get "users/edit" => "devise/registrations#edit", as: :edit_user_registration
    patch "users" => "devise/registrations#update", as: :user_registration
  end
  
  resources :notifications, only: [:index] do
    member do
      patch :mark_as_read
    end
  end
  
  # User status updates (for agents to change their own status)
  resource :user_status, only: [:update], controller: "user_status"
  
  namespace :admin do
    resources :users, only: [:index, :new, :create, :edit, :update, :destroy] do
      member do
        get :agent_dashboard
      end
    end
  end
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  # Root routing with authentication
# Define a default root so `root_path`/`root_url` helpers exist in tests.
# Use HomeController#index; it requires authentication and will redirect to Devise sign-in.
root "home#index"

authenticated :user do
  root "home#index", as: :authenticated_root
end

unauthenticated :user do
  root "landing#index", as: :unauthenticated_root
end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
