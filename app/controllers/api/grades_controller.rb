module Api
  class GradesController < BaseController
    before_action :require_instructor

    def create
      entries = params[:grades]
      if entries.blank?
        render json: { error: "Please send a list called grades." }, status: 422
        return
      end

      results = []
      entries.each do |entry|
        results << save_grade(entry)
      end

      render json: { results: results }
    end

    private

    # saves one grade entry and returns what happened to it
    def save_grade(entry)
      course = Course.find_by(code: entry[:course_code], semester: entry[:semester])
      if course.nil?
        return result(entry, "error", "Course not found")
      end

      enrollment = course.enrollments.find_by(user_id: entry[:student_id])
      if enrollment.nil?
        return result(entry, "error", "Student is not registered in this course")
      end

      item = course.assessment_items.find_by(title: entry[:assessment_title])
      if item.nil?
        return result(entry, "error", "Assessment item not found")
      end

      grade = enrollment.grades.find_or_initialize_by(assessment_item: item)
      grade.score = entry[:grade]
      if grade.save
        result(entry, "saved", "Grade saved")
      else
        result(entry, "error", grade.errors.full_messages.join(", "))
      end
    end

    def result(entry, status, message)
      {
        student_id: entry[:student_id],
        course_code: entry[:course_code],
        semester: entry[:semester],
        assessment_title: entry[:assessment_title],
        status: status,
        message: message
      }
    end
  end
end