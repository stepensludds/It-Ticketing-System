class HomeController < ApplicationController
  before_action :authenticate_user!
  
  def index
    if current_user.agent?
      load_agent_dashboard_data
    elsif current_user.admin?
      load_admin_dashboard_data
    else
      load_end_user_dashboard_data
    end
  end

  private

  def load_agent_dashboard_data
    # Time ranges for analytics
    today_start = Time.current.beginning_of_day
    week_start  = Time.current.beginning_of_week
    month_start = Time.current.beginning_of_month

    # Newest / incoming tickets
    @new_tickets = Ticket
      .with_statuses(:open)
      .unassigned
      .recent(10)
      .includes(:user, :assigned_agent)

    # Agent's active tickets
    @my_active_tickets = Ticket
      .assigned_to(current_user)
      .with_statuses(:open, :in_progress)
      .order(updated_at: :desc)
      .includes(:user)

    # Agent's recently completed tickets
    @my_recent_completed_tickets = Ticket
      .completed_by(current_user)
      .updated_since(7.days.ago)
      .order(updated_at: :desc)
      .limit(10)
      .includes(:user)

    # Agent analytics
    @tickets_completed_today = Ticket
      .completed_by(current_user)
      .updated_since(today_start)
      .count

    @tickets_completed_this_week = Ticket
      .completed_by(current_user)
      .updated_since(week_start)
      .count

    @tickets_completed_this_month = Ticket
      .completed_by(current_user)
      .updated_since(month_start)
      .count

    @priority_breakdown_this_week = Ticket
      .completed_by(current_user)
      .updated_since(week_start)
      .group(:priority)
      .count
  end

  def load_admin_dashboard_data
    # Time ranges for analytics
    today_start = Time.current.beginning_of_day
    week_start  = Time.current.beginning_of_week
    month_start = Time.current.beginning_of_month

    # Global newest / incoming tickets
    @new_tickets = Ticket
      .with_statuses(:open)
      .unassigned
      .recent(10)
      .includes(:user, :assigned_agent)

    # All active tickets (company-wide)
    active_scope = Ticket.with_statuses(:open, :in_progress)

    @active_tickets_count = active_scope.count

    @my_active_tickets = active_scope
      .order(updated_at: :desc)
      .limit(10)
      .includes(:user, :assigned_agent)

    # Global recently completed tickets
    @my_recent_completed_tickets = Ticket
      .completed
      .updated_since(7.days.ago)
      .order(updated_at: :desc)
      .limit(10)
      .includes(:user, :assigned_agent)

    # Admin analytics (company-wide)
    @tickets_completed_today = Ticket
      .completed
      .updated_since(today_start)
      .count

    @tickets_completed_this_week = Ticket
      .completed
      .updated_since(week_start)
      .count

    @tickets_completed_this_month = Ticket
      .completed
      .updated_since(month_start)
      .count

    @priority_breakdown_this_week = Ticket
      .completed
      .updated_since(week_start)
      .group(:priority)
      .count

    # Optional: Admin-specific analytics
    @tickets_by_agent_this_week = Ticket
      .completed
      .updated_since(week_start)
      .group(:assigned_agent_id)
      .count

    # Recently closed tickets
    @recently_closed_tickets = Ticket
      .where(status: :closed)
      .updated_since(7.days.ago)
      .order(updated_at: :desc)
      .limit(10)
      .includes(:user, :assigned_agent)
  end

  def load_end_user_dashboard_data
    # User's own tickets
    my_tickets = Ticket.where(user_id: current_user.id)

    # Counts by status
    @my_open_tickets = my_tickets.with_statuses(:open, :in_progress).count
    @my_resolved_tickets = my_tickets.with_statuses(:resolved).count
    @my_closed_tickets = my_tickets.with_statuses(:closed).count

    # Recent tickets list
    @my_recent_tickets = my_tickets
      .order(created_at: :desc)
      .limit(10)
      .includes(:assigned_agent)
  end
end
