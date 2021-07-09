class AddReasonInMeeting < ActiveRecord::Migration[5.2]
  def change
    add_column :meetings, :change_reason, :string
  end
end
