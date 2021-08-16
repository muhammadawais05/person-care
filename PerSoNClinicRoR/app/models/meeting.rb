class Meeting < ActiveRecord::Base
  belongs_to :scheduler, class_name: 'User', foreign_key: :scheduler_id
  has_many :meeting_attendees
  has_many :users, through: :meeting_attendees
  scope :limit_month, -> (date) { includes(:users, :meeting_attendees).where(start_time: date.beginning_of_month..date.end_of_month) }
  scope :limit_day, -> (date) { includes(:users, :meeting_attendees).where(start_time: date.utc.beginning_of_day..date.utc.end_of_day) }

  validates :start_time, presence: true
  validates :end_time, presence: true

  accepts_nested_attributes_for :meeting_attendees

  after_create :confirm_meeting_scheduled
  after_update :send_meeting_updated

  def self.limit_date(date, type)
    all
  end

  def duration
    return 0.0 if end_time.nil? || start_time.nil?
    ((end_time - start_time) / 1.hour ).round(2)
  end

  def meeting_user user_id
    if self.scheduler_id == user_id
      users.first

    else
      scheduler
    end
  end

  def confirmed?
    !meeting_attendees.where(confirmed_at: nil).any?
  end

  def chime_attendee user_id
    attendee = nil

    if self.scheduler_id == user_id
      attendee = self.scheduler_details
      attendee["Attendee"]["Avatar"] = self.scheduler.avatar.url

    else
      attendee = meeting_attendees.find_by_user_id(user_id)&.attendee_details || {}
      attendee["Attendee"]["Avatar"] = User.find(user_id).avatar.url
    end

    attendee
  end

  def create_chime_meeting
    service = ChimeService.new(self)

    if !self.meeting_created_at.present? || !service.is_meeting_active?
      service.create_meeting
    end

    self.meeting_details
  end

  def self.current_time_as_utc
    Time.now.utc
  end

  private
    def confirm_meeting_scheduled
      MailNotifier.meeting_scheduled(self).deliver_now
    end

    def send_meeting_updated
      if saved_change_to_start_time? or saved_change_to_end_time?
        MailNotifier.meeting_updated(self).deliver_now
      end
    end
end
