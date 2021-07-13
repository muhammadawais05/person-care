class MeetingAttendee < ActiveRecord::Base
  belongs_to :meeting
  belongs_to :user
  before_create :generate_token

  private
    def generate_token
      self.confirmation_token = SecureRandom.hex(35)
    end
end
