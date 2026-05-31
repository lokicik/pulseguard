class CheckResult < ApplicationRecord
  STATUSES = {
    success: "success",
    failure: "failure",
    timeout: "timeout",
    connection_error: "connection_error"
  }.freeze

  belongs_to :monitor, class_name: "EndpointMonitor"

  enum :status, STATUSES, validate: true

  validates :checked_at, presence: true
  validates :status_code, numericality: { only_integer: true, greater_than_or_equal_to: 100, less_than_or_equal_to: 599 }, allow_nil: true
  validates :response_time_ms, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  scope :recent, -> { order(checked_at: :desc, created_at: :desc) }
end
