require "test_helper"

class MonitorTest < ActiveSupport::TestCase
  test "requires a valid http url" do
    monitor = EndpointMonitor.new(
      project: projects(:house_royale),
      name: "Broken",
      url: "ftp://example.com",
      method: "GET",
      expected_status: 200,
      timeout_seconds: 5
    )

    assert_not monitor.valid?
    assert_includes monitor.errors[:url], "must be a valid http or https URL"
  end

  test "accepts all supported http methods" do
    monitor = monitors(:house_royale_api)

    %w[GET POST PUT PATCH DELETE HEAD].each do |http_method|
      monitor[:method] = http_method
      assert monitor.valid?, "Expected #{http_method} to be valid, got: #{monitor.errors.full_messages}"
    end

    monitor[:method] = "BREW"
    assert_not monitor.valid?
    assert_includes monitor.errors[:method], "is not included in the list"
  end
end
