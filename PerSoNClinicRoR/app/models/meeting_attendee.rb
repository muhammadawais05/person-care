class MeetingAttendee < ActiveRecord::Base
  belongs_to :meeting
  belongs_to :user
  before_create :generate_token
  after_create :confirm_attendee

  private
    def generate_token
      self.confirmation_token = SecureRandom.hex(35)
    end

    def confirm_attendee
      MailNotifier.send_meeting_confirmation(
        self.user,
        self.meeting.scheduler,
        self.confirmation_token
      ).deliver_now
    end
end
