Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "panel#index"

  get    "giris" => "giris#new",     as: :giris
  post   "giris" => "giris#create"
  delete "cikis" => "giris#destroy", as: :cikis
  get    "kayit" => "kayit#new",     as: :kayit
  post   "kayit" => "kayit#create"

  resources :gruplar do
    member do
      post   :basvur
      delete :ayril
    end
    resources :uyelikler, only: [:update]
    resources :oturumlar, only: [:new, :create]
  end
  resources :oturumlar, only: [:show, :edit, :update, :destroy] do
    member do
      post   :katil
      delete :vazgec
      patch  :yoklama
    end
  end
  resources :duyurular, except: [:show]
  resources :dersler, except: [:show]
  get "istatistik" => "istatistik#index", as: :istatistik
  get "takvim" => "takvim#index", as: :takvim

  namespace :admin do
    root "panel#index"
    resources :kullanicilar, only: [:index, :update]
  end

  namespace :api, defaults: { format: :json } do
    resources :groups, only: [:index, :show, :create, :update, :destroy]
    resources :sessions, only: [:index, :show]
  end
end
