class AddCouponDurationToSubscriptions < ActiveRecord::Migration[5.2]
  def change
    add_column :subscriptions, :coupon_duration, :string
    add_column :subscriptions, :promotion_code_id, :string
  end
end
