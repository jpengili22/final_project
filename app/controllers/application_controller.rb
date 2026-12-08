class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :require_login
  helper_method :current_user

  def current_user
    if session[:user_id]
      @current_user ||= User.find_by(id: session[:user_id])
    end
  end

  def require_login
    if current_user.nil?
      redirect_to login_path, alert: "Please log in first."
    end
  end

  def require_instructor
    if current_user.role != "instructor"
      redirect_to welcome_path, alert: "Only the instructor can access this page."
    end
  end

  def require_student
    if current_user.role != "student"
      redirect_to welcome_path, alert: "Only students can access this page."
    end
  end
end