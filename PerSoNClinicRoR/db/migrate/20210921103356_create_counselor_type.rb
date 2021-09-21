class CreateCounselorType < ActiveRecord::Migration[5.2]
  def change
    create_table :counsellor_types do |t|
      t.string :name

      t.timestamps
    end

    add_reference :users, :counsellor_type, index: true
  end
end
