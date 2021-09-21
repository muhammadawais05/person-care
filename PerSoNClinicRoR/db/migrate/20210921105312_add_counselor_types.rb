class AddCounselorTypes < ActiveRecord::Migration[5.2]
  def up
    ["Health/Life Style Coaches", "Therapiests"].each do |name|
      CounsellorType.create name: name
    end
    User.where(is_admin: true).update_all counsellor_type_id: CounsellorType.find_by_name("Health/Life Style Coaches").id
  end

  def down
  end
end
