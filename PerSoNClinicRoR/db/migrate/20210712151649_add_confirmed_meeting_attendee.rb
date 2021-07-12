class AddConfirmedMeetingAttendee < ActiveRecord::Migration[5.2]
  def change
    add_column :meeting_attendees, :confirmed_at, :datetime
    add_column :meeting_attendees, :confirmation_token, :string
  end
end
