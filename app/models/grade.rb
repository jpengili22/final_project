class Grade < ApplicationRecord
  belongs_to :enrollment
  belongs_to :assessment_item
end