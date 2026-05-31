class Project < ApplicationRecord
  belongs_to :user

  has_many :monitors, class_name: "EndpointMonitor", dependent: :destroy
  has_many :check_results, through: :monitors

  validates :name, presence: true
end
