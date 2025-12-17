require "test_helper"

class TicketsControllerTest < ActionDispatch::IntegrationTest
  include ActionDispatch::TestProcess::FixtureFile

  setup do
    @ticket = tickets(:one)
  end

  test "should get index" do
    sign_in users(:end_user)
    get tickets_url
    assert_response :success
  end

  test "should get new" do
    sign_in users(:end_user)
    get new_ticket_url
    assert_response :success
  end

  test "should create ticket" do
    sign_in users(:end_user)

    assert_difference("Ticket.count") do
      post tickets_url, params: { ticket: { description: @ticket.description, priority: @ticket.priority, title: @ticket.title } }
    end

    assert_redirected_to ticket_url(Ticket.last)
  end

  test "should show ticket" do
    sign_in users(:end_user)
    get ticket_url(@ticket)
    assert_response :success
  end

  test "should get edit" do
    sign_in users(:end_user)
    get edit_ticket_url(@ticket)
    assert_response :success
  end

  test "should update ticket" do
    sign_in users(:end_user)
    patch ticket_url(@ticket), params: { ticket: { description: @ticket.description, priority: @ticket.priority, title: @ticket.title } }
    assert_redirected_to ticket_url(@ticket)
  end

  test "should destroy ticket" do
    sign_in users(:admin)

    assert_difference("Ticket.count", -1) do
      delete ticket_url(@ticket)
    end

    assert_redirected_to tickets_url
  end

  test "should create ticket with attachments" do
    sign_in users(:end_user)
    file = fixture_file_upload("sample.pdf", "application/pdf")

    assert_difference("Ticket.count") do
      post tickets_url, params: {
        ticket: {
          title: "Test ticket with attachment",
          description: "Test description",
          priority: "medium",
          attachments: [file]
        }
      }
    end

    ticket = Ticket.last
    assert ticket.attachments.attached?
    assert_equal 1, ticket.attachments.count
    assert_redirected_to ticket_url(ticket)
  end

  test "should create ticket with multiple attachments" do
    sign_in users(:end_user)
    pdf_file = fixture_file_upload("sample.pdf", "application/pdf")
    image_file = fixture_file_upload("sample.png", "image/png")

    assert_difference("Ticket.count") do
      post tickets_url, params: {
        ticket: {
          title: "Test ticket with multiple attachments",
          description: "Test description",
          priority: "high",
          attachments: [pdf_file, image_file]
        }
      }
    end

    ticket = Ticket.last
    assert ticket.attachments.attached?
    assert_equal 2, ticket.attachments.count
    assert_redirected_to ticket_url(ticket)
  end

  # Sorting tests
  test "admin should be able to sort tickets by id ascending" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "id", direction: "asc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    assert tickets.first.id <= tickets.last.id
  end

  test "admin should be able to sort tickets by id descending" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "id", direction: "desc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    assert tickets.first.id >= tickets.last.id
  end

  test "admin should be able to sort tickets by title" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "title", direction: "asc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    assert tickets.first.title <= tickets.last.title
  end

  test "admin should be able to sort tickets by status" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "status", direction: "asc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    assert tickets.first.status <= tickets.last.status
  end

  test "admin should be able to sort tickets by priority" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "priority", direction: "desc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    assert tickets.first.priority >= tickets.last.priority
  end

  test "admin should be able to sort tickets by created_at" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "created_at", direction: "desc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    assert tickets.first.created_at >= tickets.last.created_at
  end

  test "assigned_agent sorting should fall back to default" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "assigned_agent", direction: "asc" }
    assert_response :success
    
    # Should fall back to default sort (created_at desc)
    tickets = assigns(:tickets).to_a
    assert tickets.first.created_at >= tickets.last.created_at
  end

  test "end_user should be able to sort their own tickets" do
    sign_in users(:end_user)
    get tickets_url, params: { sort: "priority", direction: "desc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    # Verify all tickets belong to the end user
    tickets.each do |ticket|
      assert_equal users(:end_user).id, ticket.user_id
    end
  end

  test "end_user should only see their own tickets when sorting" do
    sign_in users(:end_user)
    get tickets_url, params: { sort: "title", direction: "asc" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    # Verify all tickets belong to the end user
    tickets.each do |ticket|
      assert_equal users(:end_user).id, ticket.user_id
    end
    
    # Verify they don't see other users' tickets
    other_user_ticket = tickets(:two)
    assert_not_includes tickets, other_user_ticket
  end

  test "invalid sort column should fall back to default" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "invalid_column", direction: "asc" }
    assert_response :success
    
    # Should not raise an error and should use default sort
    tickets = assigns(:tickets).to_a
    assert_not_nil tickets
  end

  test "invalid sort direction should fall back to desc" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "id", direction: "invalid" }
    assert_response :success
    
    # Should use default direction (desc)
    tickets = assigns(:tickets).to_a
    assert tickets.first.id >= tickets.last.id
  end

  test "sorting should work without parameters (default sort)" do
    sign_in users(:admin)
    get tickets_url
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    # Default sort is created_at desc (newest first)
    assert tickets.first.created_at >= tickets.last.created_at
  end

  test "agent should be able to toggle sort direction" do
    sign_in users(:agent)
    
    # First request - ascending
    get tickets_url, params: { sort: "id", direction: "asc" }
    assert_response :success
    tickets_asc = assigns(:tickets).to_a
    
    # Second request - descending
    get tickets_url, params: { sort: "id", direction: "desc" }
    assert_response :success
    tickets_desc = assigns(:tickets).to_a
    
    # Verify the order is different
    assert_not_equal tickets_asc.first.id, tickets_desc.first.id if tickets_asc.length > 1
  end

  # Enum filtering tests
  test "admin should be able to filter tickets by status" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "status", filter: "open" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    # All tickets should have open status
    tickets.each do |ticket|
      assert_equal "open", ticket.status
    end
  end

  test "admin should be able to filter tickets by priority" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "priority", filter: "high" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    # All tickets should have high priority
    tickets.each do |ticket|
      assert_equal "high", ticket.priority
    end
  end

  test "end_user should be able to filter their tickets by status" do
    sign_in users(:end_user)
    get tickets_url, params: { sort: "status", filter: "open" }
    assert_response :success
    
    tickets = assigns(:tickets).to_a
    # All tickets should belong to end_user and have open status
    tickets.each do |ticket|
      assert_equal users(:end_user).id, ticket.user_id
      assert_equal "open", ticket.status
    end
  end

  test "invalid enum filter should show all tickets" do
    sign_in users(:admin)
    get tickets_url, params: { sort: "status", filter: "invalid_status" }
    assert_response :success
    
    # Should not filter, just show all tickets
    tickets = assigns(:tickets).to_a
    assert_not_nil tickets
  end

  test "enum filter cycles through all values" do
    sign_in users(:agent)
    
    # Test status cycling
    Ticket.statuses.keys.each do |status|
      get tickets_url, params: { sort: "status", filter: status }
      assert_response :success
    end
    
    # Test priority cycling
    Ticket.priorities.keys.each do |priority|
      get tickets_url, params: { sort: "priority", filter: priority }
      assert_response :success
    end
  end
end
