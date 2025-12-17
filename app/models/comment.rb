class Comment < ApplicationRecord
  belongs_to :ticket
  belongs_to :user

  has_many_attached :attachments

  validates :body, presence: true

  validate :validate_attachments

  private

  def validate_attachments
    return unless attachments.attached?

    attachments.each do |attachment|
      if attachment.byte_size > 10.megabytes
        errors.add(:attachments, "#{attachment.filename} is too large (max 10 MB)")
      end

      allowed_types = [
        "image/png",
        "image/jpg",
        "image/jpeg",
        "image/gif",
        "application/pdf"
      ]

      unless allowed_types.include?(attachment.content_type)
        errors.add(:attachments, "#{attachment.filename} must be an image or PDF")
      end
    end
  end
end
