module Admin
  class ProductsController < BaseController
    before_action :require_super, except: :index
    before_action :set_product, only: %i[edit update destroy]

    def index
      @products = Product.in_store(current_store).includes(:barcodes).search(params[:q]).order(:id)
    end

    def new
      @product = Product.new(stock: 0, price: 0, category: "عام", store: current_store)
      @product.barcodes.build(units: 1)
    end

    def create
      @product = Product.new(product_params.merge(store: current_store))
      @product.save ? redirect_to(admin_products_path, notice: "تمت الإضافة") : render(:new, status: :unprocessable_entity)
    end

    def edit; end

    def update
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "تم الحفظ"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.destroy
      redirect_to admin_products_path, notice: "تم الحذف"
    end

    private

    def set_product = @product = Product.in_store(current_store).find(params[:id])

    def product_params
      params.require(:product).permit(:name, :category, :price, :stock,
        barcodes_attributes: %i[id code price label units _destroy])
    end
  end
end
