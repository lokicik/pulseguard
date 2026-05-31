class User < ApplicationRecord
  has_secure_password

  has_many :projects, dependent: :destroy
  has_many :monitors, through: :projects
  has_many :check_results, through: :monitors

  before_validation :normalize_email

  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
