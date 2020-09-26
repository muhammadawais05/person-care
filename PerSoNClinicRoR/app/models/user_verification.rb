class UserVerification < ActiveRecord::Base
	class << self
		def send_verification_code(email, code)
			MailNotifier.send_verification_code_to_user(email, code).deliver
		end
		handle_asynchronously :send_verification_code
	end
end