class Api::V1::UserDeviceDataController < Api::V1::BaseController
	def create
		if params[:registration_id].blank?
			failure_response("Registration id can't be blank.")
		elsif params[:device_type].blank?
			failure_response("Device type can't be blank.")
		else
			device_data = UserDeviceData.where(registration_id: params[:registration_id]).first
			if device_data.blank?
				udd = UserDeviceData.new(user_id: current_user.id,
								registration_id: params[:registration_id],
								device_type: params[:device_type])
				if udd.save
					success_message_response("Device data created successfully.")
				else
					failure_response("Device data can't be created.")
				end
			else
				if device_data.update_attributes(user_id: current_user.id)
					success_message_response("Device data updated successfully.")
				else
					failure_response("Device data can't be update.")
				end
			end
		end
	end
end