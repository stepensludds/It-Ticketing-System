require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @agent = users(:agent)
    @end_user = users(:end_user)
  end

  # Index tests
  test "admin should get index" do
    sign_in @admin
    get admin_users_path
    assert_response :success
  end

  test "non-admin should not get index" do
    sign_in @agent
    get admin_users_path
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
  end

  # Agent Dashboard tests - As Admin
  test "admin should get agent_dashboard for agent user" do
    sign_in @admin
    get agent_dashboard_admin_user_path(@agent)
    assert_response :success
    
    # Check that instance variables are assigned
    assert_not_nil assigns(:active_tickets)
    assert_not_nil assigns(:recent_completed_tickets)
    assert_not_nil assigns(:lifetime_assigned_count)
    assert_not_nil assigns(:lifetime_completed_count)
    assert_not_nil assigns(:completed_today)
    assert_not_nil assigns(:completed_this_week)
    assert_not_nil assigns(:completed_this_month)
    assert_not_nil assigns(:priority_breakdown_last_30_days)
  end

  test "admin should see correct stats for agent with tickets" do
    sign_in @admin
    
    # Create some test tickets for the agent
    active_ticket = Ticket.create!(
      title: "Active Ticket",
      description: "Test",
      status: :open,
      priority: :medium,
      user: @end_user,
      assigned_agent: @agent
    )
    
    completed_ticket = Ticket.create!(
      title: "Completed Ticket",
      description: "Test",
      status: :resolved,
      priority: :high,
      user: @end_user,
      assigned_agent: @agent
    )
    
    get agent_dashboard_admin_user_path(@agent)
    assert_response :success
    
    # Verify the stats reflect the created tickets
    assert assigns(:lifetime_assigned_count) >= 2
    assert assigns(:lifetime_completed_count) >= 1
    assert assigns(:active_tickets).include?(active_ticket)
  end

  test "admin should not get agent_dashboard for non-agent user" do
    sign_in @admin
    get agent_dashboard_admin_user_path(@end_user)
    assert_redirected_to admin_users_path
    assert_equal "This view is only available for agents.", flash[:alert]
  end

  # Agent Dashboard tests - As Non-Admin
  test "agent should not access agent_dashboard" do
    sign_in @agent
    get agent_dashboard_admin_user_path(@agent)
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
  end

  test "end_user should not access agent_dashboard" do
    sign_in @end_user
    get agent_dashboard_admin_user_path(@agent)
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
  end

  test "unauthenticated user should not access agent_dashboard" do
    get agent_dashboard_admin_user_path(@agent)
    assert_redirected_to new_user_session_path
  end

  # Priority breakdown test
  test "admin should see priority breakdown for agent" do
    sign_in @admin
    
    # Create tickets with different priorities
    Ticket.create!(
      title: "Low Priority",
      description: "Test",
      status: :resolved,
      priority: :low,
      user: @end_user,
      assigned_agent: @agent
    )
    
    Ticket.create!(
      title: "High Priority",
      description: "Test",
      status: :closed,
      priority: :high,
      user: @end_user,
      assigned_agent: @agent
    )
    
    get agent_dashboard_admin_user_path(@agent)
    assert_response :success
    
    priority_breakdown = assigns(:priority_breakdown_last_30_days)
    assert_not_nil priority_breakdown
    assert priority_breakdown.is_a?(Hash)
  end

  # Time-based performance tests
  test "admin should see time-based performance metrics" do
    sign_in @admin
    
    # Create a ticket completed today
    Ticket.create!(
      title: "Today's Ticket",
      description: "Test",
      status: :resolved,
      priority: :medium,
      user: @end_user,
      assigned_agent: @agent,
      created_at: Time.current,
      updated_at: Time.current
    )
    
    get agent_dashboard_admin_user_path(@agent)
    assert_response :success
    
    assert assigns(:completed_today) >= 1
    assert assigns(:completed_this_week) >= 1
    assert assigns(:completed_this_month) >= 1
  end

  # Resolution time test
  test "admin should see average resolution time when tickets exist" do
    sign_in @admin
    
    # Create a completed ticket with known time difference
    Ticket.create!(
      title: "Timed Ticket",
      description: "Test",
      status: :resolved,
      priority: :medium,
      user: @end_user,
      assigned_agent: @agent,
      created_at: 2.hours.ago,
      updated_at: Time.current
    )
    
    get agent_dashboard_admin_user_path(@agent)
    assert_response :success
    
    # Average resolution time should be calculated
    assert_not_nil assigns(:average_resolution_time_hours)
  end
end
