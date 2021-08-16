class AddDurationToMeeting < ActiveRecord::Migration[5.2]
  def change
    add_column :meetings, :duration, :string
    add_column :meetings, :actual_start_time, :datetime
    add_column :meetings, :actual_end_time, :datetime
  end
end
