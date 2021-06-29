class CreateMetting < ActiveRecord::Migration[5.2]
  def change
    create_table :meetings do |t|
      t.datetime :start_time
      t.datetime :end_time
      t.references :scheduler, index: true, foreign_key: {to_table: :users}
      t.json :meeting_details
      t.datetime :meeting_created_at

      t.timestamps
    end
  end
end
