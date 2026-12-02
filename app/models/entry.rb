class Entry < ApplicationRecord
  MAX_PHOTO_BYTES = 2.megabytes

  has_one_attached :photo

  validates :name, presence: true, length: { maximum: 80 }
  validates :message, presence: true, length: { maximum: 500 }
  validate :photo_is_a_small_image

  private

  def photo_is_a_small_image
    return unless photo.attached?

    errors.add(:photo, "must be an image") unless photo.content_type.to_s.start_with?("image/")
    errors.add(:photo, "must be 2 MB or smaller") if photo.byte_size > MAX_PHOTO_BYTES
  end
end
