class CreateMeetingAttendees < ActiveRecord::Migration[5.2]
  def change
    create_table :meeting_attendees do |t|
      t.belongs_to :meeting
      t.belongs_to :user

      t.timestamps
    end
  end
end
