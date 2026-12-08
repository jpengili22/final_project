class EnrollmentsController < ApplicationController
  before_action :require_instructor
  before_action :set_course

  def index
    @enrollments = @course.enrollments
    # students who are not in this course yet, for the "add" dropdown
    @available_students = User.where(role: "student").order(:surname) - @course.students
  end

  def create
    enrollment = @course.enrollments.new(user_id: params[:user_id])
    if enrollment.save
      redirect_to course_enrollments_path(@course), notice: "Student added to the course."
    else
      redirect_to course_enrollments_path(@course), alert: enrollment.errors.full_messages.join(", ")
    end
  end

  def destroy
    enrollment = @course.enrollments.find(params[:id])
    enrollment.destroy
    redirect_to course_enrollments_path(@course), notice: "Student removed from the course.", status: :see_other
  end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end
end