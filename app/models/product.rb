class Product < ApplicationRecord
  STORES = %w[alaila demo].freeze
  has_many :barcodes, dependent: :destroy
  has_many :sale_items, dependent: :nullify
  accepts_nested_attributes_for :barcodes, allow_destroy: true,
    reject_if: ->(a) { a[:code].blank? && a[:id].blank? }

  validates :name, presence: true, length: { maximum: 120 }
  validates :category, presence: true
  validates :store, inclusion: { in: STORES }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :in_store, ->(s) { where(store: s) }
  scope :search, ->(q) {
    next all if q.blank?
    like = "%#{sanitize_sql_like(q.strip.downcase)}%"
    left_joins(:barcodes).where("LOWER(products.name) LIKE :l OR barcodes.code LIKE :l", l: like).distinct
  }

  # v1 (portfolio demo): unchanged shape.
  def as_api
    { id: id, name: name, cat: category, price: price.to_f, stock: stock, barcodes: barcodes.map(&:code) }
  end

  # v2 (customer app): barcodes with their own price/label.
  def as_api_v2
    { id: id, name: name, cat: category, price: price.to_f, stock: stock,
      barcodes: barcodes.map { |b| { code: b.code, price: b.sell_price.to_f, label: b.label, units: b.units } } }
  end
end
