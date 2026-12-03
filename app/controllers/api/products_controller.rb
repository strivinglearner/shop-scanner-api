module Api
  # Read-only. There is deliberately no create/update/destroy route here.
  class ProductsController < ActionController::API
    before_action :cors

    ALLOWED_ORIGINS = (ENV["CORS_ORIGINS"].to_s.split(",").map(&:strip).reject(&:blank?) |
      ["https://shop-scanner-app.pages.dev", "https://alaila-market.pages.dev", "https://alaila.strivinglearner.systems", "http://localhost:8080", "http://127.0.0.1:8080"]).freeze

    # v1 (portfolio demo store) and v2 (customer store) share the code; the route picks the store.
    def index
      scope = Product.in_store(store).includes(:barcodes).order(:id)
      scope = scope.where(category: params[:cat]) if params[:cat].present? && params[:cat] != "الكل"
      scope = scope.search(params[:q]) if params[:q].present?
      render json: scope.map { |p| v2? ? p.as_api_v2 : p.as_api }
    end

    def show
      p = Product.in_store(store).includes(:barcodes).find(params[:id])
      render json: (v2? ? p.as_api_v2 : p.as_api)
    end

    def by_barcode
      code = params[:code].to_s.strip
      code = "0#{code}" if code.match?(/\A\d{12}\z/)
      bc = Barcode.joins(:product).where(products: { store: store }).includes(product: :barcodes).find_by(code: code)
      bc ? render(json: (v2? ? bc.product.as_api_v2 : bc.product.as_api)) : render(json: { error: "not_found" }, status: :not_found)
    end

    private

    def v2? = params[:v] == "2"
    def store = v2? ? "alaila" : "demo"

    def cors
      origin = request.headers["Origin"]
      response.set_header("Access-Control-Allow-Origin", origin) if ALLOWED_ORIGINS.include?(origin)
      response.set_header("Vary", "Origin")
      response.set_header("Cache-Control", "public, max-age=30")
    end
  end
end
