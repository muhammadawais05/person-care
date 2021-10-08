class AddAmountToMembershipHistories < ActiveRecord::Migration[5.2]
  def change
    add_column :membership_histories, :amount, :float
  end
end
