class ChangeStatusAndPriorityToIntegerInTickets < ActiveRecord::Migration[7.1]
  def change
    # Change both columns from string → integer
    # Use 0 as default for both (we'll map it to "open" and "low")
    change_column :tickets, :status, :integer, default: 0, using: 'status::integer'
    change_column :tickets, :priority, :integer, default: 0, using: 'priority::integer'
  end
end

