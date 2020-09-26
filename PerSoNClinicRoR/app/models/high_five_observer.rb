class HighFiveObserver < ActiveRecord::Observer
  def after_create(high_five)
    Activity.create(:wall_id => high_five.wall_id, :activity_type_id => 3, :user_id => high_five.user_id)
  end
end
