class AddAssignmentToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :assigned_agent_id, :integer
    add_column :tickets, :assignment_note, :text
    add_index :tickets, :assigned_agent_id
    add_foreign_key :tickets, :users, column: :assigned_agent_id
  end
end
