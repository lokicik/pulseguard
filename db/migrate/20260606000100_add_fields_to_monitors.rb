class AddFieldsToMonitors < ActiveRecord::Migration[8.1]
  def change
    add_column :monitors, :check_interval_minutes, :integer, default: 5, null: false
    add_column :monitors, :alert_on_failure, :boolean, default: true, null: false
    add_column :monitors, :request_body, :text
    add_column :monitors, :request_headers, :jsonb
  end
end
