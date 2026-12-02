module Admin
  class BaseController < ActionController::Base
    layout "admin"
    before_action :authenticate!
    protect_from_forgery with: :exception

    private

    # HTTP Basic auth. The password lives only in the ADMIN_PASSWORD env var on the host.
    def authenticate!
      expected = ENV["ADMIN_PASSWORD"].to_s
      return head(:service_unavailable) if expected.length < 8
      authenticate_or_request_with_http_basic("Admin") do |user, pass|
        ok_user = ActiveSupport::SecurityUtils.secure_compare(user.to_s, ENV.fetch("ADMIN_USER", "admin"))
        ok_pass = ActiveSupport::SecurityUtils.secure_compare(pass.to_s, expected)
        ok_user & ok_pass
      end
    end
  end
end
