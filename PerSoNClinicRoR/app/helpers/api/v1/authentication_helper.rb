module Api::V1::AuthenticationHelper
	def valid_user_data(email, registration_id, password)
		message = nil
		if email.blank?
			message = "Email can't be blank."
		elsif password.blank?
			message = "Password can't be blank."
		elsif password.length < 8
			message = "Password is too short (minimum is 8 characters)"
		#elsif registration_id.blank?
		#	message = "Registration id can't be blank."
		else
			user = User.find_by_invitation_token(registration_id, true)
			if user.blank?
				# message = "Invalid email or registration id."
				user_email = User.where('lower(email) = ?', email.downcase).first
				if user_email.blank?
					message = "Invalid email or registration id."
				else
					if user_email.invitation_accepted_at.blank?
						message = "Invalid email or registration id."
					else
						message = "User already registered."
					end
				end
			else
				if user.email != email
					message = "Invalid email or registration id."
				end
			end
		end

		message
	end

 def valid_user_verification(email, verification_code, password)
		message = nil
		if email.blank?
			message = "Email can't be blank."
		elsif password.blank?
			message = "Password can't be blank."
		elsif password.length < 8
			message = "Password is too short (minimum is 8 characters)"
		else
                        message=nil;
	        end

		message
	end

          def valid_users(email)
                message = 0
		if email.blank?
		  message = 0
		else
                        uv =User.where('lower(email) = ?',email.downcase).first
			user = User.where('lower(email) = ? AND account_status_id = ? and healthcoach_indicator = ?',email.downcase,1,0).first
                        user1 = User.where('lower(email) = ? AND account_status_id = ? and healthcoach_indicator = ?',email.downcase,1,1).first
                        user2 = User.where('lower(email) = ? and healthcoach_indicator = ? AND invitation_token is not  null',email.downcase,1).first
                        #user3 = User.where('lower(email) = ? and account_status_id = ? AND invitation_token is not  null',email.downcase,2).first
                        user3 = User.where('lower(email) = ? and account_status_id = ? AND healthcoach_indicator = ? AND invitation_token is not  null',email.downcase,2,1).first
  user4 = User.where('lower(email) = ? and account_status_id = ? AND healthcoach_indicator = ? AND invitation_token is not  null',email.downcase,2,0).first
  user5 = User.where('lower(email) = ? AND account_status_id = ? and healthcoach_indicator = ? AND invitation_token is null',email.downcase,2,0).first
                        #user_verifications = UserVerification.where('lower(email) = ? and is_verified =  ?',email.downcase,'f').order('Created_at desc')
                            user22 = User.where('lower(email) = ? and healthcoach_indicator = ? AND healthcoach_user_id !=0 and  invitation_token is not  null',email.downcase,0).first
                        if uv.blank?

                           message = 0
                        end
                        if user1.blank?
                        else
                           message = 2
                        end
                        if user2.blank?
                        else
                           message = 1
                        end
                        if user3.blank?
                        else
                           message = 1
                        end
			 #if user_verifications.blank?
                         #else
                           # message = 1
                         #end
                         if user.blank?
                        else
                           message = 3
                        end
                       if user4.blank?
                        else
                           message = 4
                        end
                       if user5

                           message = 5
                        end
                       if user22.blank?
                        else
                           message = 1
                        end
                end
		message
	   end

	def valid_user_login_data(email, password)
		message = nil
		if email.blank?
			message = "Email can't be blank."
		elsif password.blank?
			message = "Password can't be blank."
		else
			user = User.find_by_email(email.downcase)
			if user.blank?
				message = "User not found"
			elsif !user.valid_password?(password)
				message = "Invalid email or password."
			else
				if user.is_deactive?
					message = "Your account is deactive. You will be notified when your account is activated."
				elsif user.is_deleted?
					message = "Your account is deactivated"
				end
			end
		end

		message
	end

	def valid_user_signup_data(email, screen_name, first_name, last_name, gender, age_group, phone, location, password, password_confirmation, verification_code)

		if email.blank?
			message = "Email can't be blank."
		elsif screen_name.blank?
			message = "Screen name can't be blank."
		#elsif first_name.blank?
		#	message = "First name can't be blank."
		elsif gender.blank?
			message = "Gender can't be blank."
		elsif age_group.blank?
			message = "Age group can't be blank."
		elsif password.blank?
			message = "Password can't be blank."
		elsif password_confirmation.blank?
			message = "Password confirmation can't be blank."
		elsif verification_code.blank?
			message = "verification code can't be blank."
		elsif password.length < 8
			message = "Password is too short (minimum is 8 characters)"
		elsif password != password_confirmation
			message = "Password does not matches password confirmation"
		elsif UserVerification.where('lower(email) = ?', email.downcase).first.blank?
			message = "Wrong email"
		elsif UserVerification.where('lower(email) = ?', email.downcase).first.is_verified
			message = "User already registered"
		elsif UserVerification.where(verification_code: verification_code).first.blank?
			message = "Wrong verification code"
		elsif UserVerification.where('lower(email) = ? AND verification_code = ?', email.downcase, verification_code).first.blank?
			message = "Wrong email or verification code"
		end
	end

      def valid_user_signup_data_withoutcode(email, screen_name, first_name, last_name, gender, age_group, phone, location, password, password_confirmation, verification_code, isMarketing)

		if isMarketing == "true"
			if email.blank?
				message = "Email can't be blank."
			elsif screen_name.blank?
				message = "Screen name can't be blank"
			elsif gender.blank?
				message = "Please select gender"
			elsif age_group.blank?
				message = "Please select age group"
			elsif password.blank?
				message = "Password can't be blank."
			elsif password_confirmation.blank?
				message = "Password confirmation can't be blank."
			elsif password.length < 8
				message = "Password is too short (minimum is 8 characters)"
			elsif password != password_confirmation
				message = "Password does not matches password confirmation"
			end
		else
			if email.blank?
				message = "Email can't be blank."
			elsif screen_name.blank?
				message = "Screen name can't be blank."
			elsif first_name.blank?
				message = "First name can't be blank."
			elsif gender.blank?
				message = "Gender can't be blank."
			elsif age_group.blank?
				message = "Age group can't be blank."
			elsif password.blank?
				message = "Password can't be blank."
			elsif password_confirmation.blank?
				message = "Password confirmation can't be blank."
			#elsif verification_code.blank?
				#message = "verification code can't be blank."
			elsif password.length < 8
				message = "Password is too short (minimum is 8 characters)"
			elsif password != password_confirmation
				message = "Password does not matches password confirmation"
			#elsif UserVerification.where('lower(email) = ?', email.downcase).first.blank?
				#message = "Wrong email"
			#elsif User.where('lower(email) = ?', email.downcase).first
			#	message = "User already registered"
			#elsif UserVerification.where(verification_code: verification_code).first.blank?
				#message = "Wrong verification code"
			#elsif UserVerification.where('lower(email) = ? AND verification_code = ?', email.downcase, verification_code).first.blank?
				#message = "Wrong email or verification code"
			end
		end
	end
end
