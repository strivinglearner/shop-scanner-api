class AdminUser < ApplicationRecord
  has_secure_password
  has_many :sales, dependent: :nullify
  ROLES = %w[super regular].freeze
  validates :username, presence: true, uniqueness: { case_sensitive: false }, format: { with: /\A[a-zA-Z0-9_.-]{3,32}\z/, message: "أحرف إنجليزية وأرقام فقط (3 إلى 32)" }
  validates :role, inclusion: { in: ROLES }
  validates :password, length: { minimum: 8 }, allow_nil: true
  before_validation { self.username = username.to_s.strip.downcase }
  def super? = role == "super"
  def label = display_name.presence || username
end
