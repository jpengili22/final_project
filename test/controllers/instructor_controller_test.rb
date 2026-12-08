require "test_helper"

class InstructorControllerTest < ActionDispatch::IntegrationTest
  test "should get home" do
    get instructor_home_url
    assert_response :success
  end
end
