class AssessmentItem < ApplicationRecord
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :title, presence: true, length: { maximum: 30 }, uniqueness: { scope: :course_id }
  validates :weight, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 1 }
  validate :total_weight_not_over_one

  private

  def total_weight_not_over_one
    return if weight.nil? || course.nil?
    other_weights = course.assessment_items.where.not(id: id).sum(:weight)
    if (other_weights + weight).round(4) > 1
      errors.add(:weight, "is too big, all assessment items of the course would add up to more than 100%")
    end
  end
end