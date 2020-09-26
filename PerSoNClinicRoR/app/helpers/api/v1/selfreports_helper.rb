module Api::V1::SelfreportsHelper

	def validate_selfreport_data(circle_id, event_date, event_count, activity)
		message = ""
		if circle_id.blank?
			message = "circle_id can not be blank."
		elsif event_date.blank?
			message = "event_date can not be blank."
		elsif event_count.blank?
			message = "count can not be blank."
		elsif activity.blank?
			message = "activity can not be blank."
		elsif !event_date.is_valid_date?
			message = "Invalid date"
		elsif !event_count.is_integer?
			message = "Invalid count"
		elsif !["smoke", "resist"].include?(activity)
			message = "Invalid activity"
		elsif UserCircleRole.where(:user_id => current_user.id, :circle_id => params[:circle_id]).blank?
			message = "You are not autharized"
		end
		message
	end

	def validate_selfreport_index(start_date, end_date)
		unless start_date.blank? 
			if !start_date.is_valid_date?
				message = "Wrong value for start date"
			elsif !end_date.is_valid_date?
				message = "Wrong value for end date"
			end
		end
	end
end
