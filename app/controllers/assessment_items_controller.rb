class AssessmentItemsController < ApplicationController
  before_action :require_instructor
  before_action :set_course
  before_action :set_item, only: [:edit, :update, :destroy]

  def index
    @items = @course.assessment_items
    @total = @items.sum(:weight)
  end

  def new
    @item = @course.assessment_items.new
  end

  def create
    @item = @course.assessment_items.new(item_params)
    if @item.save
      redirect_to course_assessment_items_path(@course), notice: "Assessment item was created."
    else
      render :new, status: 422
    end
  end

  def edit
  end

  def update
    if @item.update(item_params)
      redirect_to course_assessment_items_path(@course), notice: "Assessment item was updated."
    else
      render :edit, status: 422
    end
  end

  def destroy
    @item.destroy
    redirect_to course_assessment_items_path(@course), notice: "Assessment item was deleted.", status: :see_other
  end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end

  def set_item
    @item = @course.assessment_items.find(params[:id])
  end

  def item_params
    params.require(:assessment_item).permit(:title, :weight)
  end
end