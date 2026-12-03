module Admin
  class UsersController < BaseController
    before_action :require_super
    before_action :set_user, only: %i[edit update destroy]

    def index
      @users = AdminUser.order(:id)
    end

    def new
      @user = AdminUser.new(role: "regular")
    end

    def create
      @user = AdminUser.new(user_params)
      @user.save ? redirect_to(admin_users_path, notice: "تم إنشاء الحساب") : render(:new, status: :unprocessable_entity)
    end

    def edit; end

    def update
      attrs = user_params
      attrs = attrs.except(:password) if attrs[:password].blank?
      if @user == current_admin && (attrs[:role] == "regular" || attrs[:active] == "0")
        return redirect_to(admin_users_path, alert: "لا يمكنك تقليل صلاحياتك أو تعطيل حسابك")
      end
      @user.update(attrs) ? redirect_to(admin_users_path, notice: "تم الحفظ") : render(:edit, status: :unprocessable_entity)
    end

    def destroy
      return redirect_to(admin_users_path, alert: "لا يمكنك حذف حسابك") if @user == current_admin
      @user.destroy
      redirect_to admin_users_path, notice: "تم الحذف"
    end

    private

    def set_user = @user = AdminUser.find(params[:id])
    def user_params = params.require(:admin_user).permit(:username, :display_name, :password, :role, :active)
  end
end
