class Circle < ActiveRecord::Base
	has_many :user_circle_roles, :dependent => :destroy

	def invite_support_members(email, invited_by)
		user = User.invite!({:email => email, :skip_invitation => true}, invited_by)
		user_circle_role = UserCircleRole.new(user_id: user.id, role_id: Role.support_member_id, circle_id: self.id)
		if user_circle_role.save
			userv = UserVerification.where('lower(email) = ?', email.downcase)
			code = SecureRandom.hex(3)
			if userv.blank?
				UserVerification.create(email: email, verification_code: code)
			else
				userv.first.update_attributes(verification_code: code)
			end
			send_email_to_member(user,code)
		end
	end

	def send_email_to_member(user,code)
		MailNotifier.send_support_member_instraction(user,code).deliver
	end
	handle_asynchronously :send_email_to_member
	
end
