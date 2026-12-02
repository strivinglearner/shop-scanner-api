module Api
  # Read-only. There is deliberately no create/update/destroy route here.
  class ProductsController < ActionController::API
    before_action :cors

    ALLOWED_ORIGINS = (ENV["CORS_ORIGINS"].to_s.split(",").map(&:strip).presence ||
      ["https://shop-scanner-app.pages.dev", "http://localhost:8080", "http://127.0.0.1:8080"]).freeze

    def index
      scope = Product.includes(:barcodes).order(:id)
      scope = scope.where(category: params[:cat]) if params[:cat].present? && params[:cat] != "الكل"
      scope = scope.search(params[:q]) if params[:q].present?
      render json: scope.map(&:as_api)
    end

    def show
      render json: Product.includes(:barcodes).find(params[:id]).as_api
    end

    def by_barcode
      code = params[:code].to_s.strip
      code = "0#{code}" if code.match?(/\A\d{12}\z/)
      bc = Barcode.includes(product: :barcodes).find_by(code: code)
      bc ? render(json: bc.product.as_api) : render(json: { error: "not_found" }, status: :not_found)
    end

    private

    def cors
      origin = request.headers["Origin"]
      response.set_header("Access-Control-Allow-Origin", origin) if ALLOWED_ORIGINS.include?(origin)
      response.set_header("Vary", "Origin")
      response.set_header("Cache-Control", "public, max-age=30")
    end
  end
end
