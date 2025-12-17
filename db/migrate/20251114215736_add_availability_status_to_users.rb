class AddAvailabilityStatusToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :availability_status, :integer, default: 0, null: false
  end
end
