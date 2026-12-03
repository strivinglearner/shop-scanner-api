module Admin
  class BaseController < ActionController::Base
    layout "admin"
    protect_from_forgery with: :exception
    before_action :require_login
    helper_method :current_admin, :current_store, :money

    private

    def current_admin
      @current_admin ||= AdminUser.find_by(id: session[:admin_id], active: true)
    end

    # Regular admins only ever see the customer store; the super admin can switch to the demo store.
    def current_store
      return "alaila" unless current_admin&.super?
      Product::STORES.include?(session[:store]) ? session[:store] : "alaila"
    end

    def require_login
      redirect_to admin_login_path unless current_admin
    end

    def require_super
      head :forbidden unless current_admin&.super?
    end

    def money(n) = "#{ActiveSupport::NumberHelper.number_to_rounded(n.to_f, precision: 2, strip_insignificant_zeros: true)} ج"
  end
end
