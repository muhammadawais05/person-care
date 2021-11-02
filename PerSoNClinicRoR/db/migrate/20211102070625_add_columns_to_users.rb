class AddColumnsToUsers < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :focus, :text
    add_column :users, :licenses_and_certifications, :text
    add_column :users, :clinical_approaches, :text
    add_column :users, :years_of_experience, :integer, default: 0, null: false
  end
end
