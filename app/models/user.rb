class User < ApplicationRecord
  has_secure_password
  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments

  def full_name
    name + " " + surname
  end
end