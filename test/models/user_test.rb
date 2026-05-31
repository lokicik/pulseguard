require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "normalizes email before validation" do
    user = User.create!(
      email: "  MixedCase@Example.com ",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_equal "mixedcase@example.com", user.email
  end

  test "rejects duplicate email ignoring case" do
    user = User.new(
      email: users(:lokman).email.upcase,
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:email], "has already been taken"
  end
end
