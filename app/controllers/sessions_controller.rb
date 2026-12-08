class SessionsController < ApplicationController
  skip_before_action :require_login

  def new
  end

  def create
    user = User.find_by(email: params[:email].downcase)
    if user && user.authenticate(params[:password])
      session[:user_id] = user.id
      if user.role == "instructor"
        redirect_to instructor_home_path
      else
        redirect_to student_home_path
      end
    else
      flash.now[:alert] = "Wrong email or password."
      render :new, status: 422
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to welcome_path, notice: "You have logged out."
  end
end