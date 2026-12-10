class Course < ApplicationRecord
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments, source: :user
  has_many :assessment_items, dependent: :destroy

  validates :code, presence: true, length: { in: 5..6 }, uniqueness: { scope: :semester }
  validates :name, presence: true, length: { maximum: 50 }
  validates :semester, presence: true, length: { maximum: 10 },
            format: { with: /\A(Spr|Sum|Fall) \d{4}\z/, message: "must look like Fall 2026, Spr 2027 or Sum 2027" }
  validates :catalog_data, length: { maximum: 500 }

  # turns "Fall 2026" into a number we can sort by: 20263
  def self.semester_order(semester)
    term, year = semester.split(" ")
    term_numbers = { "Spr" => 1, "Sum" => 2, "Fall" => 3 }
    year.to_i * 10 + term_numbers[term].to_i
  end

  # statistics of the overall grades of all students in this course
  def statistics
    grades = []
    enrollments.each do |enrollment|
      grades << enrollment.overall_grade
    end

    if grades.empty?
      return { count: 0, min: "-", max: "-", mean: "-", std_dev: "-" }
    end

    mean = grades.sum / grades.size.to_f
    variance = grades.sum { |g| (g - mean) ** 2 } / grades.size
    {
      count: grades.size,
      min: grades.min,
      max: grades.max,
      mean: mean.round(2),
      std_dev: Math.sqrt(variance).round(2)
    }
  end
end