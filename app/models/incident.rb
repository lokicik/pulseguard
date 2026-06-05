class Incident < ApplicationRecord
  belongs_to :monitor, class_name: "EndpointMonitor"

  validates :started_at, presence: true

  scope :open, -> { where(resolved_at: nil) }
  scope :recent, -> { order(started_at: :desc) }

  def ongoing?
    resolved_at.nil?
  end

  def duration
    return duration_seconds if duration_seconds.present?
    return nil if ongoing?
    (resolved_at - started_at).to_i
  end

  def formatted_duration
    secs = duration
    return "Ongoing" if ongoing?
    return "N/A" if secs.nil?
    h = secs / 3600
    m = (secs % 3600) / 60
    s = secs % 60
    parts = []
    parts << "#{h}h" if h > 0
    parts << "#{m}m" if m > 0
    parts << "#{s}s"
    parts.join(" ")
  end
end
