require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  # Agent Dashboard Tests
  test "agent should see agent dashboard with correct data" do
    sign_in users(:agent)
    get authenticated_root_url
    assert_response :success
    
    # Check that agent-specific instance variables are assigned
    assert_not_nil assigns(:new_tickets)
    assert_not_nil assigns(:my_active_tickets)
    assert_not_nil assigns(:my_recent_completed_tickets)
    assert_not_nil assigns(:tickets_completed_today)
    assert_not_nil assigns(:tickets_completed_this_week)
    assert_not_nil assigns(:tickets_completed_this_month)
    assert_not_nil assigns(:priority_breakdown_this_week)
  end

  test "agent dashboard shows unassigned tickets" do
    sign_in users(:agent)
    get authenticated_root_url
    
    # Should include unassigned open tickets
    new_tickets = assigns(:new_tickets)
    assert new_tickets.all? { |t| t.assigned_agent_id.nil? && t.status == "open" }
  end

  test "agent dashboard shows their active tickets" do
    sign_in users(:agent)
    get authenticated_root_url
    
    # Should only include tickets assigned to this agent
    my_active = assigns(:my_active_tickets)
    assert my_active.all? { |t| t.assigned_agent_id == users(:agent).id }
    assert my_active.all? { |t| ["open", "in_progress"].include?(t.status) }
  end

  # Admin Dashboard Tests
  test "admin should see admin dashboard with company-wide data" do
    sign_in users(:admin)
    get authenticated_root_url
    assert_response :success
    
    # Check that admin-specific instance variables are assigned
    assert_not_nil assigns(:new_tickets)
    assert_not_nil assigns(:my_active_tickets)
    assert_not_nil assigns(:my_recent_completed_tickets)
    assert_not_nil assigns(:tickets_completed_today)
    assert_not_nil assigns(:tickets_completed_this_week)
    assert_not_nil assigns(:tickets_completed_this_month)
    assert_not_nil assigns(:priority_breakdown_this_week)
    assert_not_nil assigns(:tickets_by_agent_this_week)
    assert_not_nil assigns(:recently_closed_tickets)
  end

  test "admin dashboard shows recently closed tickets" do
    sign_in users(:admin)
    get authenticated_root_url
    
    # Should include recently closed tickets
    recently_closed = assigns(:recently_closed_tickets)
    assert_not_nil recently_closed
    assert recently_closed.all? { |t| t.status == "closed" }
  end

  test "admin dashboard shows all active tickets" do
    sign_in users(:admin)
    get authenticated_root_url
    
    # Should include all active tickets, not just assigned to admin
    my_active = assigns(:my_active_tickets)
    assert my_active.all? { |t| ["open", "in_progress"].include?(t.status) }
  end

  # End User Dashboard Tests
  test "end_user should see end_user dashboard with their own data" do
    sign_in users(:end_user)
    get authenticated_root_url
    assert_response :success
    
    # Check that end_user-specific instance variables are assigned
    assert_not_nil assigns(:my_open_tickets)
    assert_not_nil assigns(:my_resolved_tickets)
    assert_not_nil assigns(:my_closed_tickets)
    assert_not_nil assigns(:my_recent_tickets)
  end

  test "end_user dashboard shows only their tickets" do
    sign_in users(:end_user)
    get authenticated_root_url
    
    # Should only include tickets created by this user
    my_recent = assigns(:my_recent_tickets)
    assert my_recent.all? { |t| t.user_id == users(:end_user).id }
  end

  test "end_user should not see company-wide data" do
    sign_in users(:end_user)
    get authenticated_root_url
    
    # End users should not have access to these variables
    assert_nil assigns(:new_tickets)
    assert_nil assigns(:my_active_tickets)
    assert_nil assigns(:tickets_by_agent_this_week)
  end

  # Authentication Tests
  test "should redirect to login when not authenticated" do
    get root_url
    assert_redirected_to new_user_session_path
  end
end
