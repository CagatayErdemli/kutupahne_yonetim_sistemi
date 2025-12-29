# config/routes.rb
require 'sidekiq/web'

Rails.application.routes.draw do
  devise_for :users

  # Sidekiq Web UI (sadece admin erişebilir)
  authenticate :user, ->(user) { user.admin? } do
    mount Sidekiq::Web => '/sidekiq'
  end

  # Root
  root "books#index"

  # =====================
  # PUBLIC ROUTES
  # =====================

  resources :books, only: [:index, :show] do
    member do
      post :borrow
    end

    resources :reviews, only: [:create, :destroy]
    resources :loans, only: [:create]
  end

  resources :categories, only: [:index, :show]
  resources :authors, only: [:index, :show]

  resources :loans, only: [:index, :show] do
    member do
      patch :return_book
      patch :mark_overdue
    end

    collection do
      get :my_loans
      get :overdue
    end
  end

  resources :reviews, only: [:index]

  # =====================
  # USER DASHBOARD
  # =====================
  namespace :user do
    resource :dashboard, only: [:show]
  end

  # =====================
  # ADMIN PANEL
  # =====================
  namespace :admin do
    root "dashboard#index"

    resources :users
    resources :books
    resources :authors
    resources :categories

    resources :loans do
      member do
        patch :mark_returned
        patch :mark_overdue
      end
    end

    # Reports (GENİŞLETİLMİŞ)
    resources :reports, only: [:index] do
      collection do
        get :user_history
        get :book_status
        get :overdue_report

        # EKLENEN ROUTE'LAR
        get 'user_loans/:user_id', action: :user_loans, as: :user_loans
        get :book_status
        get :overdue_loans
        get :stats
      end
    end
  end

  # =====================
  # API
  # =====================
  namespace :api do
    namespace :v1 do
      resources :books, only: [:index, :show] do
        collection do
          get :available
          get :search
        end

        member do
          get :reviews
        end
      end

      resources :loans, only: [:create] do
        member do
          put :return
        end

        collection do
          get :overdue
        end
      end
    end
  end

  # =====================
  # HEALTH CHECK
  # =====================
  get "up" => "rails/health#show", as: :rails_health_check
end
