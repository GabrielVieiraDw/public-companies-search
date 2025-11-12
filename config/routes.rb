Rails.application.routes.draw do
  root "companies#index"

  resources :companies, only: :index

  namespace :admin do
    resources :companies, only: %i[new create]
  end
end
