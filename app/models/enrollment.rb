class Enrollment < ApplicationRecord
  belongs_to :user
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :user_id, uniqueness: { scope: :course_id, message: "is already enrolled in this course" }

  def overall_grade
    total = 0
    grades.each do |grade|
      total = total + grade.score * grade.assessment_item.weight
    end
    total.round(2)
  end
end