class CreateCoupon < ActiveRecord::Migration[5.2]
  def change
    create_table :coupons do |t|
      t.references :enterprise_subscription, foreign_key: true
      t.references :subscription, foreign_key: true
      t.datetime :usage_date
      t.string :coupon, null: false

      t.timestamps
    end
  end
end
