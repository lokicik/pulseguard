class CreateMonitors < ActiveRecord::Migration[8.1]
  def change
    create_table :monitors do |t|
      t.references :project, null: false, foreign_key: true
      t.string :name, null: false
      t.string :url, null: false
      t.string :method, null: false, default: "GET"
      t.integer :expected_status, null: false, default: 200
      t.integer :timeout_seconds, null: false, default: 5
      t.string :status, null: false, default: "pending"
      t.datetime :last_checked_at
      t.datetime :last_success_at
      t.datetime :last_failure_at

      t.timestamps
    end

    add_index :monitors, :status
  end
end
