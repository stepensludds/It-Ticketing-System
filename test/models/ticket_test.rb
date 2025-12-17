require "test_helper"

class TicketTest < ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile

  setup do
    @user = users(:one)
    @ticket = Ticket.new(
      title: "Test Ticket",
      description: "Test description",
      priority: :medium,
      status: :open,
      user: @user
    )
  end

  test "should be valid with valid attributes" do
    assert @ticket.valid?
  end

  test "should accept valid PDF attachment" do
    @ticket.attachments.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.pdf")),
      filename: "sample.pdf",
      content_type: "application/pdf"
    )
    assert @ticket.valid?
  end

  test "should accept valid image attachment" do
    @ticket.attachments.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.png")),
      filename: "sample.png",
      content_type: "image/png"
    )
    assert @ticket.valid?
  end

  test "should reject attachment larger than 10 MB" do
    # Create a mock attachment that reports size > 10 MB
    large_file = Tempfile.new(["large", ".pdf"])
    large_file.write("x" * 100) # Small actual file
    large_file.rewind

    @ticket.attachments.attach(
      io: large_file,
      filename: "large.pdf",
      content_type: "application/pdf"
    )

    # ActiveStorage::Attachment doesn't provide `stub` in Rails 8 tests; stub the blob size instead.
    blob = @ticket.attachments.first.blob
    blob.define_singleton_method(:byte_size) { 11.megabytes }

    assert_not @ticket.valid?
    assert_includes @ticket.errors[:attachments], "large.pdf is too large (max 10 MB)"

    large_file.close
    large_file.unlink
  end

  test "should reject attachment with invalid content type" do
    invalid_file = Tempfile.new(["test", ".txt"])
    invalid_file.write("test content")
    invalid_file.rewind

    @ticket.attachments.attach(
      io: invalid_file,
      filename: "test.txt",
      content_type: "text/plain"
    )

    assert_not @ticket.valid?
    assert_includes @ticket.errors[:attachments], "test.txt must be an image or PDF"

    invalid_file.close
    invalid_file.unlink
  end

  test "should accept multiple valid attachments" do
    @ticket.attachments.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.pdf")),
      filename: "sample.pdf",
      content_type: "application/pdf"
    )
    @ticket.attachments.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.png")),
      filename: "sample.png",
      content_type: "image/png"
    )

    assert @ticket.valid?
    assert_equal 2, @ticket.attachments.count
  end

  test "deleting a ticket deletes its notifications" do
    ticket = tickets(:one)

    Notification.create!(user: users(:one), ticket: ticket, message: "Test notification 1")
    Notification.create!(user: users(:agent), ticket: ticket, message: "Test notification 2")

    # Explicitly verify cascade rather than relying on global Notification.count,
    # which can be affected by fixtures/parallel tests.
    assert_difference("Notification.where(ticket_id: #{ticket.id}).count", -3) do
      ticket.destroy
    end
  end
end
