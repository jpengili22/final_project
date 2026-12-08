class Course < ApplicationRecord
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments, source: :user
  has_many :assessment_items, dependent: :destroy

  validates :code, presence: true, length: { in: 5..6 }, uniqueness: { scope: :semester }
  validates :name, presence: true, length: { maximum: 50 }
  validates :semester, presence: true, length: { maximum: 10 }
  validates :catalog_data, length: { maximum: 500 }
end