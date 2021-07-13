class Meeting < ActiveRecord::Base
  belongs_to :scheduler, class_name: 'User', foreign_key: :scheduler_id
  has_many :meeting_attendees
  has_many :users, through: :meeting_attendees
  scope :limit_month, -> (date) { where(start_time: date.beginning_of_month..date.end_of_month) }
  scope :limit_day, -> (date) { where(start_time: date.utc.beginning_of_day..date.utc.end_of_day) }

  accepts_nested_attributes_for :meeting_attendees

  after_create :confirm_attendees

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

  def chime_attendee user_id
    if self.scheduler_id == user_id
      self.scheduler_details

    else
      meeting_attendees.find_by_user_id(user_id)&.attendee_details || {}
    end
  end

  def create_chime_meeting
    service = ChimeService.new(self)

    if !self.meeting_created_at.present? || !service.is_meeting_active?
      service.create_meeting
    end

    self.meeting_details
  end

  private
    def confirm_attendees
      self.meeting_attendees.each do |attendee|
        MailNotifier.send_meeting_confirmation(
          attendee.user,
          scheduler,
          attendee.confirmation_token
        ).deliver_now
      end
    end
end
