include Api::V1::ForgotPasswordHelper
class Api::V1::ForgotPasswordController < ApplicationController
	skip_before_action :verify_authenticity_token, :authenticate_user!, :check_admin_user
	def create
		message = check_client_id_and_secret
		message = valid_forgot_password_params(params[:email]) if message.blank?
		if message.blank?
			user = User.where('lower(email) = ?', params[:email].downcase).first
			if user.blank?
				message = "Email not found."
			end
		end
		if message.blank?
			if user.send_reset_password_instructions
			  message = "You will receive an email with instructions on how to reset your password in a few minutes."
			  render :json => {status: "success", code: 200,  message: message, data: nil}
			else
			  render :json => {status: "failure", code: 422,  message: "Unprocessable entity.", data: nil}
			end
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
