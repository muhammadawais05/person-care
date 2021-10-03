class RemoveCounsellorTypeNameFromUsers < ActiveRecord::Migration[5.2]
  def change
    remove_column :users, :counsellor_type_name, :string
  end
end
