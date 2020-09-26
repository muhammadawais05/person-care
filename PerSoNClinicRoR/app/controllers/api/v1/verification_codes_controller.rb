class Api::V1::VerificationCodesController < ApplicationController
	skip_before_filter :verify_authenticity_token, :authenticate_user!, :check_admin_user
	def create
		message = check_client_id_and_secret
		message = "email cann't be blank" if params[:email].blank?
		if message.blank?
			user = UserVerification.where('lower(email) = ?', params[:email].downcase)
			code = SecureRandom.hex(3)
			if user.blank?
				UserVerification.create(email: params[:email].downcase, verification_code: code)
			else
				user.first.update_attributes(verification_code: code)
			end
			UserVerification.send_verification_code(params[:email].downcase, code)
			message = "You will receive an email with instructions in a few minutes."
			render :json => {status: "success", code: 200,  message: message, data: nil}
		else
			render :json => {status: "failure", code: 422,  message: message, data: nil}
		end
	end

	def check_client_id_and_secret
		message = ""
		app = OauthApplication.where(:uid => params[:client_id], :secret => params[:client_secret]).first
		message = "Invalid client_id or client_secret." if app.blank?
		message = "Invalid grant type." if params[:grant_type] != "password"
		message
	end
end
