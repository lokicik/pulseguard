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

  test "restricts method to get for the first milestone" do
    monitor = monitors(:house_royale_api)
    monitor[:method] = "POST"

    assert_not monitor.valid?
    assert_includes monitor.errors[:method], "is not included in the list"
  end
end
