include Api::V1::SelfreportsHelper
class Api::V1::SelfreportsController < Api::V1::BaseController

	def index
		message = validate_selfreport_index(params[:start_date], params[:end_date])
		# goal_setting = current_user.goal_setting
		# unless goal_setting.blank?
		# 	if goal_setting.goal_start_date.to_date > Date.today
		# 		end_date = Date.today
		# 		start_date = end_date - 13.days
		# 	else
		# 		if params[:start_date].blank? || params[:end_date].blank?
		# 			end_date = Date.today
		# 			week_start_date = UserDrugData.get_start_date(goal_setting)
		# 			start_date = week_start_date - 7.days
		# 			start_date = goal_setting.goal_start_date if start_date < goal_setting.goal_start_date
		# 		else
		# 			start_date = DateTime.strptime(params[:start_date], "%m/%d/%Y")
		# 			end_date = DateTime.strptime(params[:end_date], "%m/%d/%Y")
		# 		end
		# 	end
		# else

		end_date = Time.now.in_time_zone(current_user.time_zone).to_date
		start_date = end_date - 13.days
		
		invitation_accepted_date = current_user.invitation_accepted_at.in_time_zone(current_user.time_zone).to_date

		if invitation_accepted_date > start_date
			start_date = invitation_accepted_date
		end
		

		if message.blank?
			# data = UserDrugData.select(:id, :event_date, :consumption_count).order("event_date ASC").where(user_id: current_user.id, event_date: start_date..end_date).group_by{|d| d.event_date.to_date.strftime("%a")}
			data = UserDrugData.get_edit_selfreport_data(current_user.id, start_date, end_date)
			render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data}	
		else
			failure_response(message)
		end
	end

	def create
		message = validate_selfreport_data(params[:circle_id], params[:event_date], params[:event_count], params[:activity])
		event_date = DateTime.strptime(params[:event_date], "%m/%d/%Y")

		if message.blank?
			user_drug_data = UserDrugData.where(user_id: current_user.id, event_date: event_date).first
			goal_setting_id = current_user.goal_setting.blank? ? nil : current_user.goal_setting.id
			if user_drug_data.blank?
				target_count = nil
				if params[:activity] == "smoke"
					consumption_count = params[:event_count].to_i
					restricted_count = nil
				else
					consumption_count = nil
					restricted_count = params[:event_count].to_i
				end
				user_drug_data = UserDrugData.new(
					user_id: current_user.id,
					circle_id: params[:circle_id],
					goal_setting_id: goal_setting_id,
					event_date: event_date,
					target_count: target_count,
					consumption_count: consumption_count,
					restricted_count: restricted_count,
					location: params[:location]
					)

				if user_drug_data.save
					success_response("User report created successfully", nil, user_drug_data, UserDrugDataSerializer)
				else
					failure_response("User report could not be created.")
				end
			else
				if params[:activity] == "smoke"
					user_drug_data.update_attributes(consumption_count: user_drug_data.consumption_count.to_i + params[:event_count].to_i)
				else
					user_drug_data.update_attributes(restricted_count: user_drug_data.restricted_count.to_i + params[:event_count].to_i)
				end
				success_response("User report updated successfully", nil, user_drug_data, UserDrugDataSerializer)
			end
			WidgetEntry.add_entry(current_user.id, params[:circle_id].to_i, goal_setting_id, params[:activity], event_date, params[:event_count].to_i, params[:location], user_drug_data.consumption_count)
		else
			failure_response(message)
		end
	end

	def update_report
		unless params[:consumption_update].blank?
			consumption_update = eval(params[:consumption_update])
			message = params[:circle_id].blank? ? "circle_id can not be blank." : ""
			consumption_update.values.each do |v|
				unless v.is_integer?
					message = "Wrong values" unless v.blank?
				end
			end
			if message.blank?
				goal_setting = current_user.goal_setting
				goal_setting_id = goal_setting.blank? ? nil : goal_setting.id
				consumption_update.keys.each do |k|
					unless consumption_update[k].blank?
						udd = UserDrugData.where(event_date: k.to_date, user_id:current_user.id).first
						consumption_count = consumption_update[k].blank? ? nil : consumption_update[k].to_i
						if udd.blank?
							UserDrugData.create! user_id: current_user.id, event_date: k.to_date, consumption_count: consumption_count, circle_id: params[:circle_id], goal_setting_id: goal_setting_id
							EditEntry.add_entry(current_user.id, params[:circle_id], goal_setting_id, "smoke", k.to_date, consumption_update[k].to_i, params[:location], consumption_count)
						else
							if udd.consumption_count != consumption_count
								udd.update_attributes(consumption_count: consumption_count)
								EditEntry.add_entry(current_user.id, params[:circle_id], goal_setting_id, "smoke", k.to_date, consumption_update[k].to_i, params[:location], consumption_count)
							end
						end
                                        else
                                        #Code updated on 12-06-2018 for removing the value in edit progress report
                                             consumption_count = nil
					      udd1 = UserDrugData.where(event_date: k.to_date, user_id:current_user.id).first
					       if udd1.blank?
					       else
					          if udd1.consumption_count != consumption_count
							udd1.update_attributes(consumption_count: consumption_count)
							EditEntry.add_entry(current_user.id, params[:circle_id], goal_setting_id,
		                                 "smoke", k.to_date, consumption_update[k].to_i, params[:location], consumption_count)
	                                          end
                                               end
					end
				end
				
				if goal_setting.blank?
					render :json => {status: "success", code: 200,  message: "Record Updated", meta:nil, data: nil}
				else
					render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: {weekly_report: UserDrugData.weekly_report(goal_setting, nil, true), monthly_report: UserDrugData.monthly_report(goal_setting, nil)}}
				end
			else
				failure_response(message)
			end
		end
	end
end
