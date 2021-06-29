class Meeting < ActiveRecord::Base
  belongs_to :scheduler, class_name: 'User', foreign_key: :scheduler_id
  has_many :meeting_attendees
  has_many :users, through: :meeting_attendees

  accepts_nested_attributes_for :meeting_attendees

  def name
    "Event #{self.id}"
  end

  def self.limit_date(date, type)
    all
  end
end
