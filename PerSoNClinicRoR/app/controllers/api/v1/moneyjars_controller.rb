class Api::V1::MoneyjarsController < Api::V1::BaseController
	def index
		goal_setting = GoalSetting.where(:user_id => current_user.id).first
		if goal_setting.blank?
			data = {:money_jar => 0}
			render :json => {status: "success", code: 200,  message: "Record not found", meta:nil, data: data.as_json}
		else
			cost_per_unit = current_user.user_drug_cost.cost_per_unit
			data = {
				:money_jar => UserDrugData.money_jar(current_user.id, goal_setting.goal_start_date, goal_setting.current_consumption, cost_per_unit),
				:start_date => goal_setting.goal_start_date
			}
			
			render :json => {status: "success", code: 200,  message: "Records found", meta:nil, data: data.as_json}
		end
	end
end
