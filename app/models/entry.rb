class Entry < ApplicationRecord
  validates :name, presence: true, length: { maximum: 80 }
  validates :message, presence: true, length: { maximum: 500 }
end
