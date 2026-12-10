class GradesController < ApplicationController
  before_action :require_instructor
  before_action :set_enrollment
  before_action :set_grade, only: [:edit, :update, :destroy]

  def index
    @grades = @enrollment.grades
  end

  def new
    @grade = @enrollment.grades.new
    load_items
  end

  def create
    @grade = @enrollment.grades.new(params.require(:grade).permit(:assessment_item_id, :score))
    if @grade.save
      redirect_to enrollment_grades_path(@enrollment), notice: "Grade was added."
    else
      load_items
      render :new, status: 422
    end
  end

  def edit
  end

  def update
    if @grade.update(params.require(:grade).permit(:score))
      redirect_to enrollment_grades_path(@enrollment), notice: "Grade was updated."
    else
      render :edit, status: 422
    end
  end

  def destroy
    @grade.destroy
    redirect_to enrollment_grades_path(@enrollment), notice: "Grade was deleted.", status: :see_other
  end

  private

  def set_enrollment
    @enrollment = Enrollment.find(params[:enrollment_id])
    @course = @enrollment.course
    @student = @enrollment.user
  end

  def set_grade
    @grade = @enrollment.grades.find(params[:id])
  end

  # assessment items of this course that this student has no grade for yet
  def load_items
    graded_item_ids = @enrollment.grades.pluck(:assessment_item_id)
    @items = @course.assessment_items.where.not(id: graded_item_ids)
  end
end