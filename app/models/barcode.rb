class Barcode < ApplicationRecord
  belongs_to :product
  has_many :sale_items, dependent: :nullify
  validates :code, presence: true, uniqueness: true, format: { with: /\A\d{6,14}\z/, message: "يجب أن يكون من 6 إلى 14 رقماً" }
  validates :price, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :units, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  before_validation { self.code = code.to_s.gsub(/\s/, "") }

  # Price when sold under this barcode (falls back to the product's price).
  def sell_price = price || product.price
end
