class Sale < ApplicationRecord
  belongs_to :admin_user, optional: true
  has_many :sale_items, dependent: :destroy
end
