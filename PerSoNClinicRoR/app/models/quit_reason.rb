class QuitReason < ActiveRecord::Base
	has_many :goal_setting_quit_reasons
	has_many :goal_settings, :through => :goal_setting_quit_reasons
end
