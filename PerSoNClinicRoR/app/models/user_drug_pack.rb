class UserDrugPack < ActiveRecord::Base
	PACK_NAME = ["loosies", "pack", "carton"]
	PACK = 20
	CARTON = 200
	belongs_to :goal_setting
	belongs_to :user
end
