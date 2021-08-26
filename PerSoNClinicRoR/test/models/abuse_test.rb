require 'test_helper'

class AbuseTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
  def setup
    @abuse = Abuse.create(wall_id: 1, user_id: 4)
  end

  test "wall should be present"
    @abuse.wall_id = " "
    assert_not @abuse.valid?
  end

  test "user should be present"
    @abuse.user_id = " "
    assert_not @abuse.valid?
  end

end
