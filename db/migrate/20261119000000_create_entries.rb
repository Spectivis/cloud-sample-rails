class CreateEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :entries do |t|
      t.string :name, null: false, limit: 80
      t.string :message, null: false, limit: 500
      t.datetime :processed_at

      t.timestamps
    end
  end
end
