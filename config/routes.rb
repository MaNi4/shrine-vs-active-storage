Rails.application.routes.draw do
  resources :active_storage_posts, only: %i[new create show]
  resources :shrine_posts, only: %i[new create show]
end
