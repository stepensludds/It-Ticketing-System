class User < ApplicationRecord
  has_many :tickets, dependent: :destroy
  has_many :assigned_tickets, class_name: "Ticket", foreign_key: :assigned_agent_id, dependent: :nullify
  has_many :notifications, dependent: :destroy
  has_many :authored_wikis, class_name: "Wiki", foreign_key: :author_id, dependent: :nullify
  has_many :comments, dependent: :nullify
  
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable

  # Availability status enum for agents
  enum :availability_status, {
    online: 0,
    busy: 1,
    away: 2
  }

  def admin?
    role == "admin"
  end

  def agent?
    role == "agent"
  end

  def end_user?
    role == "end_user"
  end

  # Check if user is currently online (based on last activity)
  def online?
    last_seen_at.present? && last_seen_at > 5.minutes.ago
  end

end
