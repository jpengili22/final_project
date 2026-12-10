Rails.application.routes.draw do
  root "welcome#index"
  get "welcome", to: "welcome#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  get "instructor", to: "instructor#home", as: :instructor_home
  get "student", to: "student#home", as: :student_home

  get "student/grades/:id", to: "student#grades", as: :student_grades

  resources :courses do
    resources :enrollments, only: [:index, :create, :destroy]
    resources :assessment_items, except: [:show]
  end

  resources :enrollments, only: [] do
    resources :grades, except: [:show]
  end

  resources :students, except: [:show]
  resource :profile, only: [:edit, :update]

  namespace :api do
    resources :students, only: [:index, :show, :create, :update, :destroy] do
      get :transcript, on: :member
    end
    post "grades", to: "grades#create"
  end
end