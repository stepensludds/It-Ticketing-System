class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_user, only: [:edit, :update, :destroy, :agent_dashboard]

  def index
    @users = User.all.order(:id)
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    generated_password = Devise.friendly_token.first(12)
    @user.password = generated_password
    @user.password_confirmation = generated_password

    if @user.save
      flash[:notice] = "User created. Temporary password: #{generated_password}"
      redirect_to admin_users_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to admin_users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def agent_dashboard
    unless @user.agent?
      redirect_to admin_users_path, alert: "This view is only available for agents."
      return
    end

    # Time ranges
    today_start = Time.current.beginning_of_day
    week_start  = Time.current.beginning_of_week
    month_start = Time.current.beginning_of_month

    # Ticket collections
    @active_tickets = Ticket
      .assigned_to(@user)
      .with_statuses(:open, :in_progress)
      .order(updated_at: :desc)
      .includes(:user)

    @recent_completed_tickets = Ticket
      .completed_by(@user)
      .updated_since(30.days.ago)
      .order(updated_at: :desc)
      .limit(20)
      .includes(:user)

    # Lifetime stats
    @lifetime_assigned_count = Ticket.assigned_to(@user).count
    @lifetime_completed_count = Ticket.completed_by(@user).count

    # Time-based performance
    @completed_today = Ticket
      .completed_by(@user)
      .updated_since(today_start)
      .count

    @completed_this_week = Ticket
      .completed_by(@user)
      .updated_since(week_start)
      .count

    @completed_this_month = Ticket
      .completed_by(@user)
      .updated_since(month_start)
      .count

    # Priority breakdown (e.g. last 30 days)
    @priority_breakdown_last_30_days = Ticket
      .completed_by(@user)
      .updated_since(30.days.ago)
      .group(:priority)
      .count

    # Optional: basic resolution time metrics (for completed tickets)
    @average_resolution_time_hours = nil
    completed_scope = Ticket.completed_by(@user).where.not(created_at: nil, updated_at: nil)
    if completed_scope.exists?
      avg_seconds = completed_scope.average("EXTRACT(EPOCH FROM (updated_at - created_at))")
      @average_resolution_time_hours = (avg_seconds.to_f / 3600.0).round(1) if avg_seconds
    end
  end

  def destroy
    if @user.admin?
      flash[:alert] = "Admin accounts cannot be deleted."
      redirect_to admin_users_path
      return
    end

    if @user == current_user
      flash[:alert] = "You cannot delete your own account."
      redirect_to admin_users_path
      return
    end

    @user.destroy
    flash[:notice] = "User deleted."
    redirect_to admin_users_path
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def require_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "You are not authorized to access this page."
    end
  end

  def user_params
    params.require(:user).permit(:email, :role)
  end
end
