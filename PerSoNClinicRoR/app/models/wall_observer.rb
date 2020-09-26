class WallObserver < ActiveRecord::Observer
  def after_create(wall)
    if wall.parent_id.blank?
      Activity.create(:wall_id => wall.id, :activity_type_id => 1, :user_id => wall.from_user_id)
    else
      Activity.create(:wall_id => wall.id, :activity_type_id => 2, :user_id => wall.from_user_id)
    end
  end
end
