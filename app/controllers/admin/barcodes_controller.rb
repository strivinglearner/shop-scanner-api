module Admin
  class BarcodesController < BaseController
    # POST /admin/products/:product_id/barcodes  or  POST /admin/barcodes (product chosen in form)
    def create
      product = Product.find(params[:product_id] || params.dig(:barcode, :product_id))
      code = params.dig(:barcode, :code).to_s.gsub(/\s/, "")
      bc = product.barcodes.build(code: code)
      if bc.save
        redirect_to admin_products_path, notice: "تم ربط الباركود #{code} بالمنتج: #{product.name}"
      else
        redirect_to admin_products_path, alert: "تعذر الحفظ: #{bc.errors.full_messages.join(' ')} (6 إلى 14 رقماً، ولا يتكرر في منتج آخر)"
      end
    end

    def destroy
      bc = Barcode.find_by!(id: params[:id], product_id: params[:product_id])
      bc.destroy
      redirect_to admin_products_path, notice: "تم حذف الباركود #{bc.code}"
    end
  end
end
