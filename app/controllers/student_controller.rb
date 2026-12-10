class StudentController < ApplicationController
  before_action :require_student

  def home
    @enrollments = current_user.enrollments
  end

  def grades
    @enrollment = current_user.enrollments.find_by(id: params[:id])
    if @enrollment.nil?
      redirect_to student_home_path, alert: "Course not found."
    end
  end
end