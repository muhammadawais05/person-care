class AddSchedulerDetailsToMeetings < ActiveRecord::Migration[5.2]
  def change
    add_column :meetings, :scheduler_details, :json
  end
end
