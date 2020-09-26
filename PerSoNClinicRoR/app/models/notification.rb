class Notification < ActiveRecord::Base
  belongs_to :activity
  belongs_to :user
  
  def self.unread
    where(:read => false)
  end
end
