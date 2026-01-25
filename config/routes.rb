Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  namespace :api do
    namespace :v1 do
      post "order/register", to: "order#register"
      post "order/update", to: "order#update"
      get "tracking", to: "tracking#get_path"
      post "tracking/update", to: "tracking#update"
      get "support/tracking", to: "support#tracking"
    end
  end
end
