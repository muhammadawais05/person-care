class AddMeetingNoteToMeetings < ActiveRecord::Migration[5.2]
  def change
    add_column :meetings, :meeting_note, :text
  end
end
