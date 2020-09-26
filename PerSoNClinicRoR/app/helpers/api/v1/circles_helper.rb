module Api::V1::CirclesHelper
	def valid_invitees_data(invitees)
		message = ""
		if invitees.length > 10
			message = "You can not invite more than 10 members at a time."
		elsif invitees.length == 0
			message = "Invitees can not be blank."
		else
			users = User.where('lower(email) in (?)', invitees)
			unless users.blank?
				message = "The email address(es) #{users.pluck(:email).join(",")} already exists. Please try with other valid email address(es)."
			end
		end
		message
	end
end
