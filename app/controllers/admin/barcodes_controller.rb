module Admin
  class BarcodesController < BaseController
    before_action :require_super

    def create
      product = Product.in_store(current_store).find(params[:product_id] || params.dig(:barcode, :product_id))
      bc = product.barcodes.build(params.require(:barcode).permit(:code, :price, :label, :units).tap { |h| h[:price] = nil if h[:price].blank? })
      if bc.save
        redirect_to admin_products_path, notice: "تم ربط الباركود #{bc.code} بالمنتج: #{product.name}"
      else
        redirect_to admin_products_path, alert: "تعذر الحفظ: #{bc.errors.full_messages.join(' ')}"
      end
    end

    def destroy
      bc = Barcode.joins(:product).where(products: { store: current_store }).find_by!(id: params[:id], product_id: params[:product_id])
      bc.destroy
      redirect_to admin_products_path, notice: "تم حذف الباركود #{bc.code}"
    end
  end
end
