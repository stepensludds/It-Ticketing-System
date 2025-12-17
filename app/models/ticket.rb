class Ticket < ApplicationRecord
  belongs_to :user
  belongs_to :assigned_agent, class_name: "User", optional: true
  has_many :wikis, dependent: :nullify
  has_many :comments, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many_attached :attachments

  enum :status, {
    open: 0,
    in_progress: 1,
    resolved: 2,
    closed: 3
  }

  enum :priority, {
    low: 0,
    medium: 1,
    high: 2,
    urgent: 3
  }

  validates :title, presence: true
  validates :description, presence: true
  validates :status, presence: true
  validates :priority, presence: true
  validate :validate_attachments

  # Dashboard scopes
  scope :recent, ->(limit_count = 10) { order(created_at: :desc).limit(limit_count) }
  scope :unassigned, -> { where(assigned_agent_id: nil) }
  scope :assigned_to, ->(user) { where(assigned_agent_id: user.id) }
  scope :with_statuses, ->(*statuses) { where(status: statuses) }
  scope :completed, -> { where(status: [:resolved, :closed]) }
  scope :completed_by, ->(user) { completed.assigned_to(user) }
  scope :updated_since, ->(time) { where("updated_at >= ?", time) }
  scope :created_since, ->(time) { where("created_at >= ?", time) }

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
