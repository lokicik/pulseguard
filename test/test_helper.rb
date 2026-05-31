ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all
    set_fixture_class monitors: EndpointMonitor

    # Add more helper methods to be used by all tests here...
  end
end

module FaradayConnectionHelper
  def with_faraday_connection(connection)
    original_new = Faraday.method(:new)
    Faraday.define_singleton_method(:new) { |*args, **kwargs, &block| connection }
    yield
  ensure
    Faraday.define_singleton_method(:new, original_new)
  end
end

ActiveSupport::TestCase.include(FaradayConnectionHelper)
ActionDispatch::IntegrationTest.include(FaradayConnectionHelper)

class ActionDispatch::IntegrationTest
  def sign_in_as(user, password: "password123")
    post login_path, params: { email: user.email, password: password }
  end
end

WebMock.disable_net_connect!(allow_localhost: true)
