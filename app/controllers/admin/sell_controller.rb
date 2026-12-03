module Admin
  class SellController < BaseController
    def show; end

    # GET /admin/sell/lookup?code=...  -> one sellable line (barcode-specific price)
    def lookup
      code = params[:code].to_s.gsub(/\s/, "")
      code = "0#{code}" if code.match?(/\A\d{12}\z/)
      bc = Barcode.joins(:product).where(products: { store: current_store }).includes(:product).find_by(code: code)
      return render(json: { error: "not_found" }, status: :not_found) unless bc
      render json: line_for(bc.product, bc)
    end

    # GET /admin/sell/search?q=... -> sellable lines by product name (one per barcode, or the product itself)
    def search
      q = params[:q].to_s.strip
      return render(json: []) if q.length < 1
      prods = Product.in_store(current_store).includes(:barcodes).search(q).order(:name).limit(15)
      render json: prods.flat_map { |p| p.barcodes.any? ? p.barcodes.map { |b| line_for(p, b) } : [line_for(p, nil)] }
    end

    private

    def line_for(p, b)
      { key: "#{p.id}-#{b&.id || 0}", product_id: p.id, barcode_id: b&.id, name: p.name, label: b&.label,
        code: b&.code, price: (b ? b.sell_price : p.price).to_f, units: b&.units || 1, stock: p.stock }
    end
  end
end
