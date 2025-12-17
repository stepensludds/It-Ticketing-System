class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_ticket
  before_action :authorize_ticket!

  def create
    @comment = @ticket.comments.build(comment_params.merge(user: current_user))
    
    # Force internal to false for end users
    @comment.internal = false if current_user.end_user?

    if @comment.save
      # Update ticket status if agent/admin adds public comment to open ticket
      if (current_user.admin? || current_user.agent?) && !@comment.internal? && @ticket.open?
        @ticket.update(status: :in_progress)
      end

      # Send notifications
      send_comment_notifications

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("comments_list", partial: "comments/comment", locals: { comment: @comment }),
            turbo_stream.replace("new_comment", partial: "comments/form", locals: { ticket: @ticket, comment: Comment.new })
          ]
        end
        format.html { redirect_to @ticket, notice: "Comment added successfully." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("new_comment", 
            partial: "comments/form", 
            locals: { ticket: @ticket, comment: @comment })
        end
        format.html { redirect_to @ticket, alert: "Could not add comment: #{@comment.errors.full_messages.join(', ')}" }
      end
    end
  end

  private

  def set_ticket
    @ticket = Ticket.find(params[:ticket_id])
  end

  def authorize_ticket!
    # Admin and agent can comment on any ticket they can view
    return if current_user.admin? || current_user.agent?

    # End users can only comment on their own tickets
    return if @ticket.user_id == current_user.id

    redirect_to tickets_path, alert: "You are not authorized to comment on this ticket."
  end

  def comment_params
    permitted = [:body, { attachments: [] }]
    # Only allow internal parameter for admins and agents
    permitted << :internal if current_user.admin? || current_user.agent?
    params.require(:comment).permit(permitted)
  end

  def send_comment_notifications
    # Don't notify the commenter themselves
    recipients = []

    if current_user.admin? || current_user.agent?
      # Agent/admin commented - notify the ticket owner
      if @ticket.user && @ticket.user != current_user
        # Don't notify end users about internal notes
        recipients << @ticket.user unless @comment.internal?
      end
    else
      # End user commented
      # Notify assigned agent if present; otherwise notify all admins.
      # (The recipients list always excludes the commenter below.)
      if @ticket.assigned_agent && @ticket.assigned_agent != current_user
        recipients << @ticket.assigned_agent
      elsif @ticket.assigned_agent.nil?
        # No assigned agent - notify all admins
        recipients = User.where(role: "admin").where.not(id: current_user.id)
      end
    end

    recipients.each do |recipient|
      next if recipient == current_user

      Notification.create!(
        user: recipient,
        ticket: @ticket,
        message: "New comment on Ticket ##{@ticket.id}: #{@ticket.title}"
      )
    end
  end
end
