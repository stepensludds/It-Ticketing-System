class UpdateNotificationsTicketForeignKey < ActiveRecord::Migration[8.1]
  def change
    remove_foreign_key :notifications, :tickets

    add_foreign_key :notifications, :tickets, on_delete: :cascade
  end
end
