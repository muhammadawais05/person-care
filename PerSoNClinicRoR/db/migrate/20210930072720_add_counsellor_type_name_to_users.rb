class AddCounsellorTypeNameToUsers < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :counsellor_type_name, :string
  end
end
