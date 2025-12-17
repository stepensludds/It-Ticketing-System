module ApplicationHelper
  def status_badge(status)
    badge_class = case status.to_s
                  when 'open'
                    'bg-primary'
                  when 'in_progress'
                    'bg-warning text-dark'
                  when 'resolved'
                    'bg-success'
                  when 'closed'
                    'bg-secondary'
                  else
                    'bg-secondary'
                  end
    
    content_tag(:span, status.to_s.humanize, class: "badge #{badge_class}")
  end

  def priority_badge(priority)
    badge_class = case priority.to_s
                  when 'low'
                    'bg-info text-dark'
                  when 'medium'
                    'bg-warning text-dark'
                  when 'high'
                    'bg-danger'
                  when 'urgent'
                    'bg-dark'
                  else
                    'bg-secondary'
                  end
    
    content_tag(:span, priority.to_s.humanize, class: "badge #{badge_class}")
  end

  def role_badge(role)
    badge_class = case role.to_s
                  when 'admin'
                    'bg-danger'
                  when 'agent'
                    'bg-primary'
                  when 'end_user'
                    'bg-secondary'
                  else
                    'bg-secondary'
                  end
    
    content_tag(:span, role.to_s.humanize, class: "badge #{badge_class}")
  end

  # Renders an agent's email as a link (for admins) or plain text (for non-admins)
  # Returns empty string if user is nil
  # Only creates links for agent users when current user is admin
  def agent_link(user, options = {})
    return "".html_safe if user.nil?
    
    display_text = user.email
    css_class = options[:class]
    
    # Only create link if user is an agent and current user is admin
    if user.agent? && current_user&.admin?
      link_to display_text, agent_dashboard_admin_user_path(user), class: css_class
    else
      # Return plain text, optionally wrapped in span if class provided
      if css_class.present?
        content_tag(:span, display_text, class: css_class)
      else
        display_text.html_safe
      end
    end
  end
end
