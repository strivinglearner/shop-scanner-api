module Admin
  class ProductsController < BaseController
    before_action :set_product, only: %i[edit update destroy]

    def index
      @products = Product.includes(:barcodes).search(params[:q]).order(:id)
    end

    def new
      @product = Product.new(stock: 0, price: 0, category: "عام")
    end

    def create
      @product = Product.new(product_params)
      @product.save ? redirect_to(admin_products_path, notice: "تمت الإضافة") : render(:new, status: :unprocessable_entity)
    end

    def edit; end

    def update
      @product.assign_attributes(product_params)
      @product.save ? redirect_to(admin_products_path, notice: "تم الحفظ") : render(:edit, status: :unprocessable_entity)
    end

    def destroy
      @product.destroy
      redirect_to admin_products_path, notice: "تم الحذف"
    end

    private

    def set_product = @product = Product.find(params[:id])

    def product_params
      params.require(:product).permit(:name, :category, :price, :stock, :barcodes_text)
    end
  end
end
