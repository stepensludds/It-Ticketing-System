class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Track user presence by updating last_seen_at timestamp
  before_action :update_last_seen, if: :user_signed_in?

  private

  def update_last_seen
    current_user.update_column(:last_seen_at, Time.current)
  end
end
