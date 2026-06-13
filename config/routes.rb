Rails.application.routes.draw do
  namespace :api do
    namespace :v1 , defaults: { format: :json } do
    
    # 1. Rutas para administración de Usuarios
    # Restringido a index, show y create (según tus políticas de admin)
    resources :users, only: [:index, :show, :create]

    # 2. Rutas para administración de Aplicaciones
    resources :aplicaciones

    # 3. Rutas para administración de Tickets
    resources :tickets
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
