class AddCreatorIdToSubscriptions < ActiveRecord::Migration[5.2]
  def change
    add_column :subscriptions, :creator_id, :bigint
  end
end
