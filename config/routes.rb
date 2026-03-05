Rails.application.routes.draw do
  devise_for :users

  root "dashboard#index"

  resources :projects do
    resources :project_schedules, only: [:create, :update, :destroy]
  end
  resources :tickets
  resources :time_entries do
    collection { get :calendar }
  end
  get "planner", to: "planning_calendar#index", as: :planning_calendar
  resources :monthly_reports, only: [:index, :show, :create, :destroy]
  resources :analytics, only: :index
  resource :settings, only: [:show, :update], controller: :settings

  namespace :api do
    namespace :v1 do
      resources :projects, only: [:index, :show, :create, :update, :destroy]
      resources :tickets, only: [:index, :show, :create, :update, :destroy]
      resources :time_entries, only: [:index, :show, :create, :update, :destroy]
      resources :monthly_reports, only: [:index, :show, :create]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
