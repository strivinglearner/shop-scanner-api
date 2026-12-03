Rails.application.routes.draw do
  get "up" => "rails/health#show"

  # Public, read-only JSON API
  scope "/api", defaults: { format: :json } do
    get "products", to: "api/products#index"
    get "products/:id", to: "api/products#show"
    get "barcodes/:code", to: "api/products#by_barcode"
  end

  # Password-protected dashboard (the only place anything is editable)
  namespace :admin do
    resources :products, except: :show do
      resources :barcodes, only: %i[create destroy]
    end
    resources :barcodes, only: :create, as: :new_barcode
    root to: redirect("/admin/products")
  end

  root to: proc { [200, { "content-type" => "application/json" }, ['{"name":"shop-scanner-api","status":"ok","docs":"GET /api/products, /api/barcodes/:code"}']] }
end
