class Users::InvitationsController < Devise::InvitationsController
  def new
    cond = (" is_admin = false")
    cond += " and CASE WHEN users.screen_name is null THEN email ELSE screen_name END ilike '%#{params[:search]}%'" if params[:search].present?
    @existing_users = User.get_users_with_pagination(current_user, params[:page], cond) || []
    respond_to do |format|
      format.js
      format.html
    end
  end

  def create
    super
  end

  def check_for_a_special_charachter(string)
    !(/^[a-zA-Z ]+$/ =~ string).nil? ? false : true
  end
end
