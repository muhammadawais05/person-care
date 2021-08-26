require 'test_helper'

class MeetingTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
  def setup
    @meeting = Meeting.last
  end

  test "should be valid" do
    assert @meeting.valid?
  end

  test "start time should be present" do
    @meeting.start_time = " "
    assert_not @meeting.valid?
  end

  test "end time should be present" do
    @meeting.end_time = " "
    assert_not @meeting.valid?
  end
end
