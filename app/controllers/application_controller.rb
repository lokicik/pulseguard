class ApplicationController < ActionController::Base
  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_current_user

  helper_method :authenticated?, :current_user

  private

  def current_user
    Current.user
  end

  def authenticated?
    current_user.present?
  end

  def require_authentication
    return if authenticated?

    redirect_to login_path, alert: "Please log in to continue."
  end

  def set_current_user
    Current.user = User.find_by(id: session[:user_id])
  end
end
