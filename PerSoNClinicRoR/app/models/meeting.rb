class Meeting < ActiveRecord::Base
  belongs_to :scheduler, class_name: 'User', foreign_key: :scheduler_id
  has_many :meeting_attendees
  has_many :users, through: :meeting_attendees

  accepts_nested_attributes_for :meeting_attendees

  def self.limit_date(date, type)
    all
  end

  def meeting_user user_id
    if self.scheduler_id == user_id
      users.first

    else
      scheduler
    end
  end

  def chime_meeting
    ChimeService.new(self).create_meeting unless self.meeting_created_at
    self.meeting_details
  end
end
