require "test_helper"

class CommentTest < ActiveSupport::TestCase
  def setup
    @ticket = tickets(:one)
    @user = users(:end_user)
    @comment = Comment.new(
      ticket: @ticket,
      user: @user,
      body: "This is a test comment"
    )
  end

  test "should be valid with valid attributes" do
    assert @comment.valid?
  end

  test "should require body" do
    @comment.body = nil
    assert_not @comment.valid?
    assert_includes @comment.errors[:body], "can't be blank"
  end

  test "should require body to be non-blank" do
    @comment.body = "   "
    assert_not @comment.valid?
  end

  test "should belong to ticket" do
    assert_respond_to @comment, :ticket
  end

  test "should belong to user" do
    assert_respond_to @comment, :user
  end

  test "should have attachments" do
    assert_respond_to @comment, :attachments
  end

  test "should default internal to false" do
    comment = Comment.create!(
      ticket: @ticket,
      user: @user,
      body: "Test comment"
    )
    assert_equal false, comment.internal
  end

  test "should accept valid image attachment" do
    @comment.attachments.attach(
      io: File.open(Rails.root.join("test", "fixtures", "files", "sample.png")),
      filename: "sample.png",
      content_type: "image/png"
    )
    assert @comment.valid?
  end

  test "should accept valid PDF attachment" do
    @comment.attachments.attach(
      io: File.open(Rails.root.join("test", "fixtures", "files", "sample.pdf")),
      filename: "sample.pdf",
      content_type: "application/pdf"
    )
    assert @comment.valid?
  end

  test "should reject attachment larger than 10MB" do
    # Create a mock attachment that reports as too large
    large_file = Tempfile.new(["large", ".png"])
    large_file.write("x" * 100) # Write some content
    large_file.rewind

    @comment.attachments.attach(
      io: large_file,
      filename: "large.png",
      content_type: "image/png"
    )

    # ActiveStorage::Attachment doesn't provide `stub` in Rails 8 tests; stub the blob size instead.
    blob = @comment.attachments.first.blob
    blob.define_singleton_method(:byte_size) { 11.megabytes }

    assert_not @comment.valid?
    assert_includes @comment.errors[:attachments], "large.png is too large (max 10 MB)"

    large_file.close
    large_file.unlink
  end

  test "should reject attachment with invalid content type" do
    invalid_file = Tempfile.new(["test", ".txt"])
    invalid_file.write("test content")
    invalid_file.rewind

    @comment.attachments.attach(
      io: invalid_file,
      filename: "test.txt",
      content_type: "text/plain"
    )

    assert_not @comment.valid?
    assert_includes @comment.errors[:attachments], "test.txt must be an image or PDF"

    invalid_file.close
    invalid_file.unlink
  end

  test "should accept multiple valid attachments" do
    @comment.attachments.attach(
      io: File.open(Rails.root.join("test", "fixtures", "files", "sample.png")),
      filename: "sample.png",
      content_type: "image/png"
    )
    @comment.attachments.attach(
      io: File.open(Rails.root.join("test", "fixtures", "files", "sample.pdf")),
      filename: "sample.pdf",
      content_type: "application/pdf"
    )
    assert @comment.valid?
    assert_equal 2, @comment.attachments.count
  end
end
