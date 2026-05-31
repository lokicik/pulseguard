class CreateCheckResults < ActiveRecord::Migration[8.1]
  def change
    create_table :check_results do |t|
      t.references :monitor, null: false, foreign_key: true
      t.string :status, null: false
      t.integer :status_code
      t.integer :response_time_ms
      t.text :error_message
      t.datetime :checked_at, null: false

      t.timestamps
    end

    add_index :check_results, :checked_at
    add_index :check_results, :status
  end
end
