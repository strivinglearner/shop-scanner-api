class Barcode < ApplicationRecord
  belongs_to :product
  validates :code, presence: true, uniqueness: true, format: { with: /\A\d{6,14}\z/ }
end
