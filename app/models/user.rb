class User < ApplicationRecord
  has_secure_password
  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments

  before_save :downcase_email

  validates :name, presence: true, length: { maximum: 30 }
  validates :surname, presence: true, length: { maximum: 30 }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: /\A[^@\s]+@[^@\s]+\.[a-zA-Z]+\z/, message: "is not a valid email" }
  validate :name_and_surname_length
  validate :password_rules

  def full_name
    name + " " + surname
  end

  # list of courses grouped by semester, optionally only between two semesters
  def transcript(start_semester = nil, end_semester = nil)
    by_semester = {}

    enrollments.each do |enrollment|
      course = enrollment.course
      order = Course.semester_order(course.semester)

      # skip courses outside the requested range
      next if start_semester.present? && order < Course.semester_order(start_semester)
      next if end_semester.present? && order > Course.semester_order(end_semester)

      by_semester[course.semester] ||= []
      by_semester[course.semester] << {
        code: course.code,
        name: course.name,
        overall_grade: enrollment.overall_grade
      }
    end

    # turn it into a list, oldest semester first
    semesters = by_semester.keys.sort_by { |s| Course.semester_order(s) }
    semesters.map { |s| { semester: s, courses: by_semester[s] } }
  end

  private

  def downcase_email
    self.email = email.downcase
  end

  def name_and_surname_length
    if name.present? && surname.present? && (name + surname).length > 50
      errors.add(:base, "Name and surname together must not be longer than 50 characters")
    end
  end

  def password_rules
    return if password.nil?   # password not being changed
    if password.length < 8 || password !~ /[A-Z]/ || password !~ /[a-z]/ || password !~ /[0-9]/
      errors.add(:password, "must be at least 8 characters and contain an uppercase letter, a lowercase letter and a number")
    end
  end
end