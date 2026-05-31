require "test_helper"

class CheckResultTest < ActiveSupport::TestCase
  test "requires checked_at" do
    check_result = CheckResult.new(monitor: monitors(:house_royale_api), status: "success")

    assert_not check_result.valid?
    assert_includes check_result.errors[:checked_at], "can't be blank"
  end

  test "allows successful result with response time and status code" do
    check_result = CheckResult.new(
      monitor: monitors(:house_royale_api),
      status: "success",
      status_code: 200,
      response_time_ms: 150,
      checked_at: Time.current
    )

    assert check_result.valid?
  end
end
