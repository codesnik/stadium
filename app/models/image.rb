class Image < ApplicationRecord
  has_one_attached :original

  validates :key, presence: true, uniqueness: true
end
