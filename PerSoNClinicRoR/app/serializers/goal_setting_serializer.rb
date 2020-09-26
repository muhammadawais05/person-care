class GoalSettingSerializer < ActiveModel::Serializer
  attributes :id, :user_id, :circle_id, :current_consumption, :target_rate, :goal_method_id, :goal_start_date, :goal_end_date, :location, :image_url
  has_one :user_drug_pack, serializer: UserDrugPackSerializer
  has_many :goal_setting_quit_reasons, serializer: GoalSettingQuitReasonSerializer

  	def image_url
		object.image.url
	end

	def goal_method
		#####################
	end
end
