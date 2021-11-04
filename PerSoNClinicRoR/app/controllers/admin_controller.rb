class AdminController < ApplicationController
  def new
    @user = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where("users.id = ?",1).first
  end

  def create
    if User.where("email = ?", params[:user][:email]).exists?
      cookies[:message] = "failure"
      SendNotification.send_adminaccount_activation_notification('lead@personclinic.net','1471',params[:user][:password])
      redirect_to new_admin_path

    else
      user = User.new create_params
      cookies[:message] = "success"

      if user.save
        healthservice = UserHealthcoach.new(user_id: user.id, healthcoach_type: params[:healthcoach_type])

        if healthservice.save
          cookies[:message] = "success"
          SendNotification.send_adminaccount_activation_notification(user.email, user.id, params[:user][:password])

        else
          cookies[:message] = "failure"
        end

      else
        cookies[:message] = "failure"

      end
      redirect_to healthcoach_index_path
    end
  end

  private
  def create_params
    screen_name = params[:user][:first_name]+ ' ' +params[:user][:last_name]
    params.require(:user).permit( :first_name, :last_name, :gender, :age_group, :email, :password, :password_confirmation, :description, :counsellor_type_id, :focus, :years_of_experience, :licenses_and_certifications, :clinical_approaches )
    .merge(screen_name: screen_name, is_admin: true, account_status_id: 2)
  end
end
