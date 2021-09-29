class CreateMembershipHistories < ActiveRecord::Migration[5.2]
  def change
    create_table :membership_histories do |t|
      t.references :user, foreign_key: true
      t.references :user_healthcoach, foreign_key: {to_table: :users}
      t.datetime :start_date
      t.datetime :end_date

      t.timestamps
    end
  end
end
