class EndpointMonitor < ApplicationRecord
  STATUSES = {
    pending: "pending",
    up: "up",
    down: "down",
    paused: "paused"
  }.freeze
  HTTP_METHODS = ["GET"].freeze

  self.table_name = "monitors"

  belongs_to :project

  has_many :check_results, -> { order(checked_at: :desc, created_at: :desc) }, foreign_key: :monitor_id, dependent: :destroy

  enum :status, STATUSES, default: :pending, validate: true

  validates :name, presence: true
  validates :url, presence: true
  validates :method, presence: true, inclusion: { in: HTTP_METHODS }
  validates :expected_status, numericality: { only_integer: true, greater_than_or_equal_to: 100, less_than_or_equal_to: 599 }
  validates :timeout_seconds, numericality: { only_integer: true, greater_than: 0 }
  validate :url_must_be_http_or_https

  private

  def url_must_be_http_or_https
    parsed_uri = URI.parse(url.to_s)
    return if parsed_uri.is_a?(URI::HTTP) && parsed_uri.host.present?

    errors.add(:url, "must be a valid http or https URL")
  rescue URI::InvalidURIError
    errors.add(:url, "must be a valid http or https URL")
  end
end
