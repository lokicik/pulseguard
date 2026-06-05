class Project < ApplicationRecord
  belongs_to :user

  has_many :monitors, class_name: "EndpointMonitor", dependent: :destroy
  has_many :check_results, through: :monitors
  has_many :incidents, through: :monitors

  validates :name, presence: true
  validates :public_token, uniqueness: true, allow_nil: true

  before_create :generate_public_token

  private

  def generate_public_token
    loop do
      self.public_token = SecureRandom.urlsafe_base64(16)
      break unless Project.exists?(public_token: public_token)
    end
  end
end
