module Admin
  class SessionsController < BaseController
    skip_before_action :require_login, only: %i[new create]
    layout "login"
    rate_limit to: 10, within: 3.minutes, only: :create,
      with: -> { redirect_to admin_login_path, alert: "محاولات كثيرة. انتظر دقائق ثم حاول مرة أخرى." }

    def new
      redirect_to admin_products_path if current_admin
    end

    def create
      user = AdminUser.find_by(username: params[:username].to_s.strip.downcase, active: true)
      if user&.authenticate(params[:password].to_s)
        reset_session
        session[:admin_id] = user.id
        redirect_to admin_root_path
      else
        flash.now[:alert] = "اسم المستخدم أو كلمة المرور غير صحيحة"
        render :new, status: :unauthorized
      end
    end

    def destroy
      reset_session
      redirect_to admin_login_path
    end

    def store
      return head(:forbidden) unless current_admin&.super?
      session[:store] = params[:store] if Product::STORES.include?(params[:store])
      redirect_back fallback_location: admin_products_path
    end
  end
end
