class WelcomeController < ApplicationController
  skip_before_action :require_login

  def index
    # all different semesters, newest first
    all_semesters = Course.distinct.pluck(:semester)
    all_semesters = all_semesters.sort_by { |s| Course.semester_order(s) }.reverse

    # keep only the last 5
    @semesters = all_semesters.first(5)

    # courses of those semesters, newest semester first
    @courses = Course.where(semester: @semesters).to_a
    @courses = @courses.sort_by { |c| [-Course.semester_order(c.semester), c.code] }
  end
end