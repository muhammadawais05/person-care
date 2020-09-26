module Api::V1::GoalSettingsHelper
	def validate_goal_setting_data(circle_id, current_consumption, goal_method_id, goal_start_date, goal_end_date, goal_setting_quit_reason, target_rate, pack_name, pack_cost)
		message = ""

		if circle_id.blank?
			message = "circle_id can not be blank."
		elsif current_consumption.blank?
			message = "current_consumption can not be blank."
		elsif goal_method_id.blank?
			message = "goal_method can not be blank."
		elsif goal_start_date.blank?
			message = "goal_start_date can not be blank."
		elsif goal_end_date.blank?
			message = "goal_end_date can not be blank."
		elsif goal_setting_quit_reason.blank?
			message = "goal_setting_quit_reason can not be blank."
		elsif target_rate.blank?
			message = "target_rate can not be blank."
		elsif pack_name.blank?
			message = "pack_name can not be blank."
		elsif pack_cost.blank?
			message = "pack_cost can not be blank."

		elsif UserCircleRole.where(circle_id: circle_id, user_id: current_user.id).blank?
			message = "You are not a member of this circle."
		elsif !current_consumption.is_integer?
			message = "current_consumption should be an integer value"
		elsif GoalMethod.all.pluck(:id).include?(goal_method_id)
			message = "Wrong value for goal method"
		elsif !goal_start_date.is_valid_date?
			message = "Wrong value for start date"
		elsif !goal_end_date.is_valid_date?
			message = "Wrong value for end date"
		elsif !(goal_setting_quit_reason - QuitReason.all.pluck(:id)).empty?
			message = "Wrong value for goal quit reason"
		elsif !target_rate.is_integer?
			message = "Wrong value for goal target rate"
		elsif !UserDrugPack::PACK_NAME.include?(pack_name)
			message = "Wrong value for goal pack name"
		# elsif !pack_cost.is_float?
		# 	message = "Wrong value for goal pack cost"
		end
					
	end

	def validate_goal_setting_start_date(goal_setting)
		#get_goal_settings_duration(goal_setting)
	end

	def get_goal_settings_duration(goal_setting)
		message = case(goal_setting.goal_method.name)
		when "Cut out 25% each week"
			cut_25_percentage_per_week(goal_setting)
		when "Cut out 1 cig/day"
			cut_1_cig_per_day(goal_setting)
		when "Pick quit date and drop my cig use evenly"
			cut_cig_use_evenly(goal_setting)
		when "Cut out 1 cig a week"
			cut_1_cig_per_week(goal_setting)
		when "Drop down all at once"
			cut_all_at_once(goal_setting)
		end
		message
	end

	def cut_25_percentage_per_week(goal_setting)
		message = ""
		# if (goal_setting.goal_start_date + (4 * 7).days) - 1.days != goal_setting.goal_end_date
		# 	message = "Start date should be #{(goal_setting.goal_end_date - (4 * 7).days - 1.days)}"
		# end

		d = 28
		n = goal_setting.current_consumption
		ge = goal_setting.goal_end_date
		gs = ge - d
		if gs != goal_setting.goal_start_date
			message = "Start date should be #{gs}"
		end

		message
	end

	def cut_1_cig_per_day(goal_setting)
		message = ""
		# no_of_cig_to_reduce = goal_setting.current_consumption - goal_setting.target_rate
		# if goal_setting.goal_start_date.to_date + no_of_cig_to_reduce.days - 1.days != goal_setting.goal_end_date.to_date
		# 	message = "Start date should be #{goal_setting.goal_end_date - no_of_cig_to_reduce.days + 1.days}"
		# end

		d = goal_setting.current_consumption
		n = goal_setting.current_consumption
		ge = goal_setting.goal_end_date
		gs = ge - d
		if gs != goal_setting.goal_start_date
			message = "Start date should be #{gs}"
		end
		message
	end

	def cut_cig_use_evenly(goal_setting)
		message = ""
		if goal_setting.goal_start_date.blank?
			message = "goal_start_date can not be blank."
		end
		message
	end

	def cut_1_cig_per_week(goal_setting)
		message = ""
		# no_of_cig_to_reduce = (goal_setting.current_consumption - goal_setting.target_rate - 1)
		# if goal_setting.goal_start_date + (no_of_cig_to_reduce * 7).days != goal_setting.goal_end_date
		# 	message = "Start date should be #{goal_setting.goal_end_date - (no_of_cig_to_reduce * 7).days}"
		# end

		d = goal_setting.current_consumption * 7
		n = goal_setting.current_consumption
		ge = goal_setting.goal_end_date
		gc = goal_setting.target_rate
		gs = ge - d
		if gs != goal_setting.goal_start_date
			message = "Start date should be #{gs}"
		end
		message
	end

	def cut_all_at_once(goal_setting)
		if goal_setting.goal_start_date.to_date != goal_setting.goal_end_date.to_date
			message = "Start date should be #{goal_setting.goal_end_date}"
		end
	end
end
