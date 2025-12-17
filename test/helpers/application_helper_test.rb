require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  include ApplicationHelper

  setup do
    @admin = users(:admin)
    @agent = users(:agent)
    @end_user = users(:end_user)
  end

  test "agent_link returns empty string for nil user" do
    assert_equal "", agent_link(nil)
  end

  test "agent_link returns plain text for non-agent user" do
    result = agent_link(@end_user)
    assert_equal @end_user.email, result
    assert_not_includes result, "<a"
  end

  test "agent_link returns link for agent when current user is admin" do
    # Simulate admin being logged in
    def current_user
      users(:admin)
    end

    result = agent_link(@agent)
    assert_includes result, "<a"
    assert_includes result, @agent.email
    assert_includes result, agent_dashboard_admin_user_path(@agent)
  end

  test "agent_link returns plain text for agent when current user is not admin" do
    # Simulate agent being logged in
    def current_user
      users(:agent)
    end

    result = agent_link(@agent)
    assert_equal @agent.email, result
    assert_not_includes result, "<a"
  end

  test "agent_link returns plain text for agent when current user is end_user" do
    # Simulate end_user being logged in
    def current_user
      users(:end_user)
    end

    result = agent_link(@agent)
    assert_equal @agent.email, result
    assert_not_includes result, "<a"
  end

  test "agent_link accepts css class option" do
    # Simulate admin being logged in
    def current_user
      users(:admin)
    end

    result = agent_link(@agent, class: "custom-class")
    assert_includes result, "custom-class"
  end

  test "agent_link with class option for non-admin wraps in span" do
    # Simulate end_user being logged in
    def current_user
      users(:end_user)
    end

    result = agent_link(@agent, class: "custom-class")
    assert_includes result, "<span"
    assert_includes result, "custom-class"
    assert_includes result, @agent.email
  end
end
