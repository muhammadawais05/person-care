class GoalSetting < ActiveRecord::Base
	belongs_to :goal_method
	has_many :goal_setting_quit_reasons, :dependent => :destroy
	has_many :quit_reasons, :through => :goal_setting_quit_reasons
	has_one :user_drug_pack, :dependent => :destroy
  belongs_to :user

  default_scope { order(created_at: :desc) }

	has_attached_file :image,
  		:url => "/system/:attachment/:id/:style/:basename.:extension",
  		:path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension"

  	validates_attachment_content_type :image, :content_type => ["image/jpg", "image/jpeg", "image/png", "image/gif"]

  	def create_user_drug_cost
      user_drug_cost = UserDrugCost.where(user_id: self.user_id, drug_type_id: DrugType.first.id, goal_setting_id: self.id).destroy_all
  		UserDrugCost.create(user_id: self.user_id, drug_type_id: DrugType.first.id, goal_setting_id: self.id, cost_per_unit: self.user_drug_pack.cost_per_unit)
  	end
  	handle_asynchronously :create_user_drug_cost

end
