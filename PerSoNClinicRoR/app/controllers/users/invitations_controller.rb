class Users::InvitationsController < Devise::InvitationsController

	def create	
		super
	end

  def check_for_a_special_charachter(string)   
	  !(/^[a-zA-Z ]+$/ =~ string).nil? ? false : true
	end


end
