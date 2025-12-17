class TicketsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_ticket, only: %i[ show edit update destroy close claim assign_to_agent unassign_agent ]

  # GET /tickets
  def index
    @tickets =
      if current_user.admin? || current_user.agent?
        Ticket.all
      else
        current_user.tickets
      end
    
    # Apply sorting
    @tickets = apply_sorting(@tickets)
  end

  # GET /tickets/1
  def show
  end

  # GET /tickets/new
  def new
    @ticket = current_user.tickets.new
  end

  # GET /tickets/1/edit
  def edit
  end

  # POST /tickets
  def create
    @ticket = current_user.tickets.new(ticket_params)

    # Ensure status defaults to open if not set (for end users)
    @ticket.status ||= :open

    if @ticket.save
      redirect_to @ticket, notice: "Ticket was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /tickets/1
  def update
    if @ticket.update(ticket_params)
      redirect_to @ticket, notice: "Ticket was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # PATCH /tickets/1/close
  def close
    unless can_close_ticket?(@ticket)
      redirect_to tickets_path, alert: "You are not authorized to close this ticket."
      return
    end

    if @ticket.closed?
      redirect_to @ticket, notice: "Ticket is already closed."
    else
      if @ticket.update(status: :closed)
        redirect_to @ticket, notice: "Ticket was closed."
      else
        redirect_to @ticket, alert: "Could not close ticket."
      end
    end
  end

  # DELETE /tickets/1
  def destroy
    # Check if there are any wikis referencing this ticket
    if @ticket.wikis.exists?
      redirect_to ticket_path(@ticket), alert: "Cannot delete this ticket because there are wiki articles referencing it. Delete or detach the wiki first."
      return
    end

    @ticket.destroy!
    redirect_to tickets_url, notice: "Ticket was successfully destroyed."
  end

  # PATCH /tickets/1/claim
  def claim
    unless current_user.admin? || current_user.agent?
      redirect_to @ticket, alert: "Only agents and admins can claim tickets."
      return
    end

    if @ticket.assigned_agent_id.present? && !current_user.admin?
      redirect_to @ticket, alert: "This ticket is already assigned."
      return
    end

    @ticket.assigned_agent = current_user
    @ticket.assignment_note = nil

    if @ticket.save
      # Create notification for the agent who claimed the ticket
      Notification.create!(
        user: current_user,
        ticket: @ticket,
        message: "You claimed ticket ##{@ticket.id}: #{@ticket.title}"
      )
      redirect_to @ticket, notice: "You have claimed this ticket."
    else
      redirect_to @ticket, alert: "Could not claim ticket."
    end
  end

  # PATCH /tickets/1/assign_to_agent
  def assign_to_agent
    unless current_user.admin?
      redirect_to @ticket, alert: "Only admins can assign tickets."
      return
    end

    agent = User.find_by(id: params[:agent_id])
    
    unless agent&.agent?
      redirect_to @ticket, alert: "Selected user is not an agent."
      return
    end

    @ticket.assigned_agent = agent
    @ticket.assignment_note = params[:assignment_note]

    if @ticket.save
      # Create notification for the assigned agent
      note_text = @ticket.assignment_note.present? ? " - Note: #{@ticket.assignment_note}" : ""
      Notification.create!(
        user: agent,
        ticket: @ticket,
        message: "A ticket has been assigned to you (##{@ticket.id}): #{@ticket.title}#{note_text}"
      )
      redirect_to @ticket, notice: "Ticket assigned to #{agent.email}."
    else
      redirect_to @ticket, alert: "Could not assign ticket."
    end
  end

  # PATCH /tickets/1/unassign_agent
  def unassign_agent
    unless current_user.admin?
      redirect_to @ticket, alert: "Only admins can unassign tickets."
      return
    end

    previous_agent = @ticket.assigned_agent
    @ticket.assigned_agent = nil
    @ticket.assignment_note = params[:assignment_note]

    if @ticket.save
      # Create notification for the previously assigned agent
      if previous_agent
        note_text = @ticket.assignment_note.present? ? " - Note: #{@ticket.assignment_note}" : ""
        Notification.create!(
          user: previous_agent,
          ticket: @ticket,
          message: "You have been unassigned from ticket ##{@ticket.id}: #{@ticket.title}#{note_text}"
        )
      end
      redirect_to @ticket, notice: "Agent unassigned from ticket."
    else
      redirect_to @ticket, alert: "Could not unassign agent."
    end
  end

  private

    # Whitelist of sortable columns
    SORTABLE_COLUMNS = {
      'id' => 'tickets.id',
      'title' => 'tickets.title',
      'requester' => 'users.email',
      'created_at' => 'tickets.created_at',
      'updated_at' => 'tickets.updated_at'
    }.freeze

    def sort_column
      SORTABLE_COLUMNS[params[:sort]] || 'tickets.created_at'
    end

    def sort_direction
      %w[asc desc].include?(params[:direction]) ? params[:direction] : 'desc'
    end

    def apply_sorting(scope)
      # Handle enum filtering for status and priority
      if params[:sort] == 'status' && params[:filter].present?
        status_value = params[:filter]
        scope = scope.where(status: status_value) if Ticket.statuses.key?(status_value)
      elsif params[:sort] == 'priority' && params[:filter].present?
        priority_value = params[:filter]
        scope = scope.where(priority: priority_value) if Ticket.priorities.key?(priority_value)
      end
      
      column = sort_column
      direction = sort_direction
      
      # Handle joins for associated columns
      if column == 'users.email'
        scope = scope.joins(:user)
      end
      
      scope.order("#{column} #{direction}")
    end

    def set_ticket
      if current_user.admin? || current_user.agent?
        @ticket = Ticket.find(params[:id])
      else
        @ticket = current_user.tickets.find(params[:id])
      end
    end

    def ticket_params
      # Everyone can edit title, description, priority on tickets they have access to
      permitted = [:title, :description, :priority]

      # Only admins/agents can set arbitrary status
      permitted << :status if current_user.admin? || current_user.agent?

      # Allow multiple file attachments
      permitted << { attachments: [] }

      params.require(:ticket).permit(permitted)
    end

    def can_close_ticket?(ticket)
      current_user.admin? || current_user.agent? || ticket.user == current_user
    end
end
