module Api::V1::ForgotPasswordHelper
	def valid_forgot_password_params(email)
		message = ""
		if email.blank?
			message = "Email can not be blank."
		end
		message
	end
end
