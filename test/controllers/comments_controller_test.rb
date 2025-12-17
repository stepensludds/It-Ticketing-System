require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @agent = users(:agent)
    @end_user = users(:end_user)
    @another_end_user = users(:another_end_user)
    @ticket = tickets(:one)  # owned by end_user
    @other_ticket = tickets(:two)  # owned by another_end_user
  end

  # Authentication tests
  test "should require authentication to create comment" do
    post ticket_comments_path(@ticket), params: {
      comment: { body: "Test comment" }
    }
    assert_redirected_to new_user_session_path
  end

  # Admin tests
  test "admin can create public comment on any ticket" do
    sign_in @admin
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Admin comment" }
      }
    end
    
    comment = Comment.last
    assert_equal "Admin comment", comment.body
    assert_equal false, comment.internal
    assert_equal @admin, comment.user
    assert_redirected_to @ticket
  end

  test "admin can create internal note" do
    sign_in @admin
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Internal note", internal: true }
      }
    end
    
    comment = Comment.last
    assert_equal true, comment.internal
  end

  test "admin public comment on open ticket changes status to in_progress" do
    sign_in @admin
    @ticket.update(status: :open)
    
    post ticket_comments_path(@ticket), params: {
      comment: { body: "Working on it", internal: false }
    }
    
    @ticket.reload
    assert_equal "in_progress", @ticket.status
  end

  test "admin internal note does not change ticket status" do
    sign_in @admin
    @ticket.update(status: :open)
    
    post ticket_comments_path(@ticket), params: {
      comment: { body: "Internal note", internal: true }
    }
    
    @ticket.reload
    assert_equal "open", @ticket.status
  end

  # Agent tests
  test "agent can create public comment on any ticket" do
    sign_in @agent
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Agent comment" }
      }
    end
    
    comment = Comment.last
    assert_equal "Agent comment", comment.body
    assert_equal false, comment.internal
  end

  test "agent can create internal note" do
    sign_in @agent
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Internal agent note", internal: true }
      }
    end
    
    comment = Comment.last
    assert_equal true, comment.internal
  end

  test "agent public comment on open ticket changes status to in_progress" do
    sign_in @agent
    @ticket.update(status: :open)
    
    post ticket_comments_path(@ticket), params: {
      comment: { body: "Starting work", internal: false }
    }
    
    @ticket.reload
    assert_equal "in_progress", @ticket.status
  end

  # End user tests
  test "end_user can create public comment on own ticket" do
    sign_in @end_user
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "User comment" }
      }
    end
    
    comment = Comment.last
    assert_equal "User comment", comment.body
    assert_equal false, comment.internal
  end

  test "end_user cannot create internal note even if they try" do
    sign_in @end_user
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Trying internal", internal: true }
      }
    end
    
    comment = Comment.last
    assert_equal false, comment.internal  # Should be forced to false
  end

  test "end_user cannot comment on others tickets" do
    sign_in @end_user
    
    assert_no_difference("Comment.count") do
      post ticket_comments_path(@other_ticket), params: {
        comment: { body: "Unauthorized comment" }
      }
    end
    
    assert_redirected_to tickets_path
    assert_equal "You are not authorized to comment on this ticket.", flash[:alert]
  end

  test "end_user comment does not change ticket status" do
    sign_in @end_user
    @ticket.update(status: :open)
    
    post ticket_comments_path(@ticket), params: {
      comment: { body: "User comment" }
    }
    
    @ticket.reload
    assert_equal "open", @ticket.status
  end

  # Attachment tests
  test "can attach files to comment" do
    sign_in @admin
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: {
          body: "Comment with attachment",
          attachments: [
            fixture_file_upload("test/fixtures/files/sample.png", "image/png")
          ]
        }
      }
    end
    
    comment = Comment.last
    assert comment.attachments.attached?
    assert_equal 1, comment.attachments.count
  end

  test "can attach multiple files to comment" do
    sign_in @admin
    
    assert_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: {
          body: "Comment with multiple attachments",
          attachments: [
            fixture_file_upload("test/fixtures/files/sample.png", "image/png"),
            fixture_file_upload("test/fixtures/files/sample.pdf", "application/pdf")
          ]
        }
      }
    end
    
    comment = Comment.last
    assert_equal 2, comment.attachments.count
  end

  # Notification tests
  test "agent comment notifies ticket owner" do
    sign_in @agent
    
    assert_difference("Notification.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Agent reply" }
      }
    end
    
    notification = Notification.last
    assert_equal @end_user, notification.user
    assert_equal @ticket, notification.ticket
    assert_includes notification.message, "New comment on Ticket"
  end

  test "admin comment notifies ticket owner" do
    sign_in @admin
    
    assert_difference("Notification.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Admin reply" }
      }
    end
    
    notification = Notification.last
    assert_equal @end_user, notification.user
  end

  test "internal note does not notify end user" do
    sign_in @agent
    
    assert_no_difference("Notification.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Internal note", internal: true }
      }
    end
  end

  test "end_user comment notifies assigned agent" do
    sign_in @another_end_user
    @other_ticket.update(assigned_agent: @agent)
    
    assert_difference("Notification.count") do
      post ticket_comments_path(@other_ticket), params: {
        comment: { body: "User question" }
      }
    end
    
    notification = Notification.last
    assert_equal @agent, notification.user
  end

  test "end_user comment on unassigned ticket notifies admins" do
    sign_in @end_user
    @ticket.update(assigned_agent: nil)
    
    # Should notify admin (but not the commenter)
    assert_difference("Notification.count", 1) do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "Need help" }
      }
    end
    
    notification = Notification.last
    assert_equal @admin, notification.user
  end

  test "does not notify commenter themselves" do
    sign_in @end_user

    # Ensure this ticket won't notify admins via the "unassigned ticket" path
    @ticket.update!(assigned_agent: @agent)

    # end_user is the ticket owner, so there should be no notification *to them*
    assert_no_difference("Notification.where(user: @end_user).count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "My own comment" }
      }
    end
  end

  # Validation tests
  test "cannot create comment without body" do
    sign_in @admin
    
    assert_no_difference("Comment.count") do
      post ticket_comments_path(@ticket), params: {
        comment: { body: "" }
      }
    end
  end

  # Turbo Stream tests
  test "responds with turbo_stream format" do
    sign_in @admin
    
    post ticket_comments_path(@ticket), params: {
      comment: { body: "Test comment" }
    }, as: :turbo_stream
    
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end
end
