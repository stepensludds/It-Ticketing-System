class UserStatusController < ApplicationController
  before_action :authenticate_user!

  def update
    unless current_user.agent?
      redirect_back fallback_location: root_path, alert: "Only agents can change status."
      return
    end

    status = params[:availability_status]

    if User.availability_statuses.key?(status)
      current_user.update!(availability_status: status)
      redirect_back fallback_location: root_path, notice: "Status updated to #{status.humanize}."
    else
      redirect_back fallback_location: root_path, alert: "Invalid status."
    end
  end
end
