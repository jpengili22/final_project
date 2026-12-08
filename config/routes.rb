Rails.application.routes.draw do
  resources :courses
  root "welcome#index"
  get "welcome", to: "welcome#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  get "instructor", to: "instructor#home"
  get "student", to: "student#home"
end