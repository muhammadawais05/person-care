module Api::V1::UsersHelper
	def validate_user_fields(age_group, gender, preferred)
		message = ""
		unless age_group.blank?
			message = "Wrong age group" unless User::AGE_GROUP.include? age_group
		end
		unless gender.blank?
			message = "Wrong gender" unless User::GENDER.include? gender
		end
		unless preferred.blank?
			message = "Wrong preferred" unless User::PREFERRED.include? preferred
		end
		message
	end

	def validate_change_password_fields(current_password, password, password_confirmation)
		message = ""
		user = current_user
		if current_password.blank?
			message = "Current password can not be blank."
		elsif password.blank?
			message = "Password can not be blank."
		elsif password_confirmation.blank?
			message = "Confirmation of password can not be blank."
		elsif !user.valid_password?(current_password)
			message = "Invalid old password."
		elsif password.length < 8
			message = "Password is too short (minimum is 8 characters)"
		elsif password != password_confirmation
			message ="Password confirmation doesn't match Password"
		end

	end

    def validate_change_sms_fields(sms_subscription)       
        message = ""           
               
   if sms_subscription.blank?               
        message = "sms subscription can not be blank."         

        end       
   end 
end
