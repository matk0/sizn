Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  # User profile
  get 'profile', to: 'profile#show', as: :profile
  get 'profile/edit', to: 'profile#edit', as: :edit_profile
  patch 'profile', to: 'profile#update', as: :update_profile

  root "pages#home"

  # User dashboard
  get 'dashboard', to: 'dashboard#index', as: :dashboard

  # GDPR and Legal routes
  get 'gdpr', to: 'gdpr#dashboard', as: :gdpr_dashboard
  get 'gdpr/export', to: 'gdpr#export_data', as: :gdpr_export_data
  patch 'gdpr/consent', to: 'gdpr#update_consent', as: :gdpr_update_consent
  delete 'gdpr/delete', to: 'gdpr#request_deletion', as: :gdpr_request_deletion
  
  get 'privacy-policy', to: 'legal#privacy_policy', as: :privacy_policy
  get 'terms-of-service', to: 'legal#terms_of_service', as: :terms_of_service
  get 'cookie-policy', to: 'legal#cookie_policy', as: :cookie_policy
  get 'gdpr-rights', to: 'legal#gdpr_rights', as: :gdpr_rights

  resources :foods, only: [ :index, :show ] do
    resources :interests, only: [ :new, :create, :show, :destroy ]
    
    # Combined registration + interest creation for logged-out users
    get 'register_interest', to: 'register_interests#new'
    post 'register_interest', to: 'register_interests#create'
  end

  # Store management routes
  resources :stores, only: [ :show, :new, :create, :edit, :update ] do
    member do
      get :success
      patch :toggle_active
    end
    resources :store_items, except: [ :show ]
  end

  namespace :api do
    namespace :v1 do
      post 'sessions', to: 'sessions#create'
      delete 'sessions', to: 'sessions#destroy'

      resources :foods, only: [ :index, :show ] do
        resources :interests, only: [ :create ]
      end
      
      # Store management API
      resources :stores do
        member do
          patch :toggle_active
        end
        resources :store_items, except: [ :show ]
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
