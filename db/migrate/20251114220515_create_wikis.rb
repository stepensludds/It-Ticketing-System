class CreateWikis < ActiveRecord::Migration[8.1]
  def change
    create_table :wikis do |t|
      t.string :title, null: false
      t.text :content, null: false
      t.references :ticket, foreign_key: true, null: true
      t.references :author, foreign_key: { to_table: :users }, null: false

      t.timestamps
    end
  end
end
