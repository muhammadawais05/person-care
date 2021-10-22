class AddDurationToSubscription < ActiveRecord::Migration[5.2]
  def change
    add_column :subscriptions, :duration, :integer
  end
end
