class Product < ApplicationRecord
  has_many :barcodes, dependent: :destroy
  validates :name, presence: true, length: { maximum: 120 }
  validates :category, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :search, ->(q) {
    next all if q.blank?
    like = "%#{sanitize_sql_like(q.strip.downcase)}%"
    left_joins(:barcodes).where("LOWER(products.name) LIKE :l OR barcodes.code LIKE :l", l: like).distinct
  }

  # Virtual attribute for the admin form: one barcode per line.
  def barcodes_text
    barcodes.map(&:code).join("\n")
  end

  def barcodes_text=(text)
    @pending_codes = text.to_s.split(/[\s,]+/).map(&:strip).reject(&:blank?).uniq
  end

  validate :pending_codes_valid
  after_save :sync_barcodes

  def as_api
    { id: id, name: name, cat: category, price: price.to_f, stock: stock, barcodes: barcodes.map(&:code) }
  end

  private

  def pending_codes_valid
    return unless @pending_codes
    bad = @pending_codes.reject { |c| c.match?(/\A\d{6,14}\z/) }
    errors.add(:barcodes_text, "باركود غير صالح (6 إلى 14 رقماً): #{bad.join(', ')}") if bad.any?
    taken = Barcode.where(code: @pending_codes).where.not(product_id: id).pluck(:code)
    errors.add(:barcodes_text, "باركود مستخدم في منتج آخر: #{taken.join(', ')}") if taken.any?
  end

  def sync_barcodes
    return unless @pending_codes
    barcodes.where.not(code: @pending_codes).destroy_all
    (@pending_codes - barcodes.reload.map(&:code)).each { |c| barcodes.create!(code: c) }
    @pending_codes = nil
  end
end
