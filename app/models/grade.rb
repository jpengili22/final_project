class Grade < ApplicationRecord
  belongs_to :enrollment
  belongs_to :assessment_item

  validates :score, presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 120 }
  validates :assessment_item_id, uniqueness: { scope: :enrollment_id, message: "already has a grade for this student" }
  validate :item_belongs_to_same_course

  private

  def item_belongs_to_same_course
    if enrollment && assessment_item && enrollment.course_id != assessment_item.course_id
      errors.add(:assessment_item, "does not belong to this course")
    end
  end
end