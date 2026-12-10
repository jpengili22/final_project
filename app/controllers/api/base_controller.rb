module Api
  class BaseController < ActionController::API
    include ActionController::HttpAuthentication::Basic::ControllerMethods

    before_action :authenticate

    private

    # every API request must send email + password (HTTP Basic auth)
    def authenticate
      authenticate_or_request_with_http_basic do |email, password|
        user = User.find_by(email: email.downcase)
        if user && user.authenticate(password)
          @current_user = user
        end
      end
    end

    def require_instructor
      if @current_user.role != "instructor"
        render json: { error: "Only the instructor can do this." }, status: :forbidden
      end
    end
  end
end