class WikisController < ApplicationController
  before_action :authenticate_user!
  before_action :require_agent_or_admin!, except: [:index, :show, :destroy]
  before_action :set_wiki, only: [:show, :edit, :update, :destroy]

  def index
    @wikis = Wiki.includes(:author, :ticket).order(created_at: :desc)
    if params[:q].present?
      q = "%#{params[:q]}%"
      @wikis = @wikis.where("title ILIKE ? OR content ILIKE ?", q, q)
    end
  end

  def show
  end

  def new
    @wiki = Wiki.new

    if params[:ticket_id].present?
      @ticket = Ticket.find(params[:ticket_id])
      # Pre-fill wiki fields
      @wiki.title = "Issue: #{@ticket.title}"
      @wiki.ticket = @ticket
      # Pre-fill original issue fields (agent can edit/redact before saving)
      @wiki.original_title = @ticket.title
      @wiki.original_description = @ticket.description
    end
  end

  def create
    @wiki = Wiki.new(wiki_params)
    @wiki.author = current_user

    if @wiki.save
      redirect_to @wiki, notice: "Wiki created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @wiki.update(wiki_params)
      redirect_to @wiki, notice: "Wiki updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless can_delete_wiki?(@wiki)
      redirect_to wikis_path, alert: "You are not authorized to delete this article."
      return
    end

    @wiki.destroy
    redirect_to wikis_path, notice: "Wiki article was successfully deleted."
  end

  private

  def set_wiki
    @wiki = Wiki.find(params[:id])
  end

  def wiki_params
    params.require(:wiki).permit(:title, :content, :ticket_id, :original_title, :original_description)
  end

  def require_agent_or_admin!
    unless current_user.admin? || current_user.agent?
      redirect_to wikis_path, alert: "You are not authorized to access the wiki."
    end
  end

  def can_delete_wiki?(wiki)
    return false unless current_user

    return true if current_user.admin?
    return true if current_user.agent? && wiki.author == current_user

    false
  end
end
