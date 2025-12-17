module TicketsHelper
  def sortable(column, title = nil)
    title ||= column.titleize
    direction = column == params[:sort] && params[:direction] == "asc" ? "desc" : "asc"
    
    # Determine the icon to display
    icon = if column == params[:sort]
             params[:direction] == "asc" ? "bi-arrow-up" : "bi-arrow-down"
           else
             "bi-arrow-down-up"
           end
    
    # Add active class if this is the current sort column
    css_class = column == params[:sort] ? "text-primary fw-bold" : "text-decoration-none text-dark"
    
    link_to tickets_path(sort: column, direction: direction), class: "#{css_class} d-flex align-items-center gap-1", style: "white-space: nowrap;" do
      concat content_tag(:span, title)
      concat content_tag(:i, "", class: "bi #{icon} small")
    end
  end
  
  def enum_filter(column, title = nil)
    title ||= column.titleize
    
    # Get enum values based on column
    enum_values = case column
                  when 'status'
                    Ticket.statuses.keys
                  when 'priority'
                    Ticket.priorities.keys
                  else
                    []
                  end
    
    # Determine current filter and next filter
    current_filter = params[:sort] == column ? params[:filter] : nil
    
    if current_filter.present? && enum_values.include?(current_filter)
      current_index = enum_values.index(current_filter)
      next_filter = enum_values[(current_index + 1) % enum_values.length]
    else
      # If no filter or invalid, start with first value
      next_filter = enum_values.first
    end
    
    # Determine display text and styling
    if current_filter.present? && enum_values.include?(current_filter)
      display_text = "#{title}: #{current_filter.humanize}"
      css_class = "text-primary fw-bold"
      icon = "bi-funnel-fill"
    else
      display_text = title
      css_class = "text-decoration-none text-dark"
      icon = "bi-funnel"
    end
    
    link_to tickets_path(sort: column, filter: next_filter), class: "#{css_class} d-flex align-items-center gap-1", style: "white-space: nowrap;" do
      concat content_tag(:span, display_text)
      concat content_tag(:i, "", class: "bi #{icon} small")
    end
  end
end
