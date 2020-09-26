class GoalSettingQuitReason < ActiveRecord::Base
	belongs_to :goal_setting
	belongs_to :quit_reason
end
