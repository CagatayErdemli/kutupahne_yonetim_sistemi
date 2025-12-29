# config/routes.rb
Rails.application.routes.draw do
  get "authors/index"
  get "authors/show"
  get "categories/index"
  get "categories/show"
  get "reviews/create"
  get "reviews/destroy"
  get "loans/index"
  get "loans/show"
  get "loans/my_loans"
  get "loans/overdue"
  get "loans/return_book"
  get "books/index"
  get "books/show"
  get "books/new"
  get "books/create"
  get "books/edit"
  get "books/update"
  get "books/destroy"
  devise_for :users
  
  # Root path
  root "books#index"

  # Books routes
  resources :books do
    member do
      post :borrow
    end
    resources :reviews, only: [:create, :destroy]
  end

  # Categories
  resources :categories, only: [:index, :show]

  # Authors
  resources :authors, only: [:index, :show]

  # Loans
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

  # Reviews
  resources :reviews, only: [:index]

  # User dashboard
  namespace :user do
    resource :dashboard, only: [:show]
  end

  # Admin panel
  namespace :admin do
    get "reports/index"
    get "reports/user_history"
    get "reports/book_status"
    get "reports/overdue_report"
    get "loans/index"
    get "loans/show"
    get "loans/mark_returned"
    get "authors/index"
    get "authors/new"
    get "authors/create"
    get "authors/edit"
    get "authors/update"
    get "authors/destroy"
    get "categories/index"
    get "categories/new"
    get "categories/create"
    get "categories/edit"
    get "categories/update"
    get "categories/destroy"
    get "books/index"
    get "books/new"
    get "books/create"
    get "books/edit"
    get "books/update"
    get "books/destroy"
    get "users/index"
    get "users/show"
    get "users/edit"
    get "users/update"
    get "users/destroy"
    get "dashboard/index"
    root "dashboard#index"
    resources :users
    resources :books
    resources :categories
    resources :authors
    resources :loans do
      member do
        patch :mark_returned
      end
    end
    resources :reports, only: [:index] do
      collection do
        get :user_history
        get :book_status
        get :overdue_report
      end
    end
  end

  # API endpoints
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

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end