include Api::V1::GoalSettingsHelper
class Api::V1::GoalSettingsController < Api::V1::BaseController

	def index
		goal_setting = GoalSetting.where(:user_id => current_user.id).first

		if goal_setting.blank?
			failure_response("No records found")
		else
			success_response("Records found", nil, goal_setting, GoalSettingSerializer)
		end
		
	end
	def new
		data = {
			:goal_methods => GoalMethod.all.as_json(only: [:id, :name]),
			:quit_reasons => QuitReason.all.as_json(only: [:id, :name])
		}
		render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
	end

	def create
		if params[:goal_setting_quit_reason].blank?
			goal_setting_quit_reason = ""
		else
			goal_setting_quit_reason = params[:goal_setting_quit_reason].split(",").map(&:strip).map { |i| i.to_i }
		end
		message = validate_goal_setting_data(params[:circle_id], params[:current_consumption], params[:goal_method_id], params[:goal_start_date], params[:goal_end_date], goal_setting_quit_reason, params[:target_rate], params[:pack_name], params[:pack_cost])
		if message.blank?
			message = "We are sorry, but it seems that your goal settings have already been saved. Please click on 'Goal Settings' in the menu to see your goal." unless GoalSetting.where(user_id: current_user.id).blank?
		end
		if message.blank?
			goal_setting = GoalSetting.new(
				user_id: current_user.id,
				circle_id: params[:circle_id].to_i,
				current_consumption: params[:current_consumption].to_i,
				goal_method_id: params[:goal_method_id].to_i,
				goal_start_date: DateTime.strptime(params[:goal_start_date], "%m/%d/%Y"),
				goal_end_date: DateTime.strptime(params[:goal_end_date], "%m/%d/%Y"),
				target_rate: params[:target_rate].to_i,
				location: params[:location],
				image: params[:image]
			)
			message = validate_goal_setting_start_date(goal_setting)
			if message.blank?
				current_user.update_attributes(:background_image => params[:image]) unless params[:image].blank?
				goal_setting_quit_reason.each do |qr|
					goal_setting.goal_setting_quit_reasons << GoalSettingQuitReason.new(quit_reason_id: qr)
				end
				if params[:pack_name] == 'pack'
					quantity = UserDrugPack::PACK
				elsif params[:pack_name] == 'carton'
					quantity = UserDrugPack::CARTON
				else
					quantity = 1
				end
						
				goal_setting.build_user_drug_pack(pack_name: params[:pack_name], pack_cost: params[:pack_cost].to_f, user_id: current_user.id, quantity_per_pack: quantity, cost_per_unit: (params[:pack_cost].to_f / quantity), drug_type_id: DrugType.first.id)
				if goal_setting.save
					goal_setting.create_user_drug_cost
					success_response("Goal setting created successfully", nil, goal_setting, GoalSettingSerializer)
				else
					failure_response("Goal setting could not be created.")
				end
			else
				failure_response(message)
			end
		else
			failure_response(message)
		end
	end

	def update
		if params[:goal_setting_quit_reason].blank?
			goal_setting_quit_reason = ""
		else
			goal_setting_quit_reason = params[:goal_setting_quit_reason].split(",").map(&:strip).map { |i| i.to_i }
		end
		message = validate_goal_setting_data(params[:circle_id], params[:current_consumption], params[:goal_method_id], params[:goal_start_date], params[:goal_end_date], goal_setting_quit_reason, params[:target_rate], params[:pack_name], params[:pack_cost])
		if message.blank?
			goal_setting = GoalSetting.where(circle_id: params[:circle_id], id: params[:id], user_id: current_user.id).first
			if goal_setting.blank?
				failure_response("You are not authorized to change this goal setting.")
			else
				# goal_setting.goal_setting_quit_reasons.delete_all

				# goal_setting.user_id = current_user.id
				# goal_setting.circle_id = params[:circle_id].to_i
				# goal_setting.current_consumption = params[:current_consumption].to_i
				# goal_setting.goal_method_id = params[:goal_method_id].to_i
				# goal_setting.goal_start_date = DateTime.strptime(params[:goal_start_date], "%m/%d/%Y")
				# goal_setting.goal_end_date = DateTime.strptime(params[:goal_end_date], "%m/%d/%Y")
				# goal_setting.target_rate = params[:target_rate].to_i
				# goal_setting.location = params[:location]
				# goal_setting.image = params[:image]
				
				# goal_setting_quit_reason.each do |qr|
				# 	goal_setting.goal_setting_quit_reasons << GoalSettingQuitReason.new(quit_reason_id: qr)
				# end
				# if params[:pack_name] == 'pack'
				# 	quantity = UserDrugPack::PACK
				# elsif params[:pack_name] == 'carton'
				# 	quantity = UserDrugPack::CARTON
				# else
				# 	quantity = params[:current_consumption].to_i
				# end

				new_goal_setting = GoalSetting.new(
					user_id: current_user.id,
					circle_id: params[:circle_id].to_i,
					current_consumption: params[:current_consumption].to_i,
					goal_method_id: params[:goal_method_id].to_i,
					goal_start_date: DateTime.strptime(params[:goal_start_date], "%m/%d/%Y"),
					goal_end_date: DateTime.strptime(params[:goal_end_date], "%m/%d/%Y"),
					target_rate: params[:target_rate].to_i,
					location: params[:location],
					image: params[:image]
				)
				message = validate_goal_setting_start_date(new_goal_setting)
				if message.blank?
					current_user.update_attributes(:background_image => params[:image]) unless params[:image].blank?
					goal_setting_quit_reason.each do |qr|
						new_goal_setting.goal_setting_quit_reasons << GoalSettingQuitReason.new(quit_reason_id: qr)
					end
					if params[:pack_name] == 'pack'
						quantity = UserDrugPack::PACK
					elsif params[:pack_name] == 'carton'
						quantity = UserDrugPack::CARTON
					else
						quantity = 1
					end
							
					new_goal_setting.build_user_drug_pack(pack_name: params[:pack_name], pack_cost: params[:pack_cost].to_f, user_id: current_user.id, quantity_per_pack: quantity, cost_per_unit: (params[:pack_cost].to_f / quantity), drug_type_id: DrugType.first.id)
					if new_goal_setting.save
						new_goal_setting.create_user_drug_cost
						success_response("Goal setting updated successfully", nil, new_goal_setting, GoalSettingSerializer)
					else
						failure_response("Goal setting could not be updated.")
					end
				else
					failure_response(message)
				end
			end 
		else
			failure_response(message)
		end

	end
end
