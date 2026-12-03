class SaleItem < ApplicationRecord
  belongs_to :sale
  belongs_to :product, optional: true
  belongs_to :barcode, optional: true
  def line_total = unit_price * qty
end
