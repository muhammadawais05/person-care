class Users::InvitationsController < Devise::InvitationsController
  def new
    cond = (" is_admin = false")
    @existing_users = User.get_users_with_pagination current_user, params[:page], cond, 7
  end
	def create	
		super
	end

  def check_for_a_special_charachter(string)   
	  !(/^[a-zA-Z ]+$/ =~ string).nil? ? false : true
	end


end
