class CounsellorType < ActiveRecord::Base
  has_many :users

  def self.health_coach_id
    CounsellorType.find_by_name("Health/Life Style Coaches").id
  end

  def self.therapiests_id
    CounsellorType.find_by_name("Therapiests").id
  end
end
