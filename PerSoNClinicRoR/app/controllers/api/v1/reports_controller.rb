class Api::V1::ReportsController < Api::V1::BaseController

	def index
		user = User.where(id: params[:user_id]).first
		if user.blank?
			message = "No user found"
		else
			message = nil
		end
		if message.blank?
			goal_setting = user.goal_setting
			if goal_setting.blank?
				# failure_response("No records found")
				render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: {totay_target: "N/A", weekly_report: UserDrugData.weekly_report_without_goal_setting(current_user.id), monthly_report: UserDrugData.monthly_report_without_goal_setting(current_user.id)}}	
			else
				render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: {totay_target: UserDrugData.totay_target(goal_setting), weekly_report: UserDrugData.weekly_report(goal_setting, nil, true), monthly_report: UserDrugData.monthly_report(goal_setting, nil)}}	
			end
		else
			failure_response(message)
		end
	end
end
