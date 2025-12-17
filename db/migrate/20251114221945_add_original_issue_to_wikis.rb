class AddOriginalIssueToWikis < ActiveRecord::Migration[8.1]
  def change
    add_column :wikis, :original_title, :string
    add_column :wikis, :original_description, :text
  end
end
