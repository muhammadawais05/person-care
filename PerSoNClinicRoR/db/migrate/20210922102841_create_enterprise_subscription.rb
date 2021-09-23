class CreateEnterpriseSubscription < ActiveRecord::Migration[5.2]
  def change
    create_table :enterprise_subscriptions do |t|
      t.string :name, null: false
      t.float :percentage_off
      t.float :amount_off
      t.integer :number_of_subscriptions, null: false
      t.datetime :end_of_subscription

      t.timestamps
    end

    add_reference :subscriptions, :enterprise_subscription, index: true
    add_column :subscriptions, :status, :string
  end
end
