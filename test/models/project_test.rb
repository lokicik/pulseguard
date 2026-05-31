require "test_helper"

class ProjectTest < ActiveSupport::TestCase
  test "requires a name" do
    project = Project.new(user: users(:lokman), name: "")

    assert_not project.valid?
    assert_includes project.errors[:name], "can't be blank"
  end

  test "belongs to a user" do
    assert_equal users(:lokman), projects(:house_royale).user
  end
end
