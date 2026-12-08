class StudentsController < ApplicationController
  before_action :require_instructor
  before_action :set_student, only: [:edit, :update, :destroy]

  def index
    @students = User.where(role: "student").order(:surname, :name)
  end

  def new
    @student = User.new
  end

  def create
    @student = User.new(student_params)
    @student.role = "student"
    if @student.save
      redirect_to students_path, notice: "Student was created."
    else
      render :new, status: 422
    end
  end

  def edit
  end

  def update
    if @student.update(student_params)
      redirect_to students_path, notice: "Student was updated."
    else
      render :edit, status: 422
    end
  end

  def destroy
    @student.destroy
    redirect_to students_path, notice: "Student was deleted.", status: :see_other
  end

  private

  def set_student
    @student = User.find_by(id: params[:id], role: "student")
    if @student.nil?
      redirect_to students_path, alert: "Student not found."
    end
  end

  def student_params
    permitted = params.require(:user).permit(:name, :surname, :email, :password)
    # when editing, an empty password means "keep the old one"
    if permitted[:password].blank?
      permitted.delete(:password)
    end
    permitted
  end
end