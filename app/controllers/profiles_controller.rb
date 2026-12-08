class ProfilesController < ApplicationController
  before_action :require_instructor

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if @user.update(profile_params)
      redirect_to instructor_home_path, notice: "Your personal info was updated."
    else
      render :edit, status: 422
    end
  end

  private

  def profile_params
    permitted = params.require(:user).permit(:name, :surname, :email, :password)
    if permitted[:password].blank?
      permitted.delete(:password)
    end
    permitted
  end
end