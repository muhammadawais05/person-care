class AdminController < ApplicationController
	def new
	#	@user = User.new
                         @user = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where("users.id = ?",1).first
	end

	def create
                if User.where("email = ?", params[:user][:email]).exists?
                        cookies[:message] = "failure";
                        SendNotification.send_adminaccount_activation_notification('lead@personclinic.net','1471',params[:user][:password])
                       redirect_to new_admin_path 
                else
                      #flash[:sucess] = "User lready exisits" + " &nbsp;"
                      screen_name = params[:user][:first_name]+ ' ' +params[:user][:last_name]
                      user = User.create! :screen_name => screen_name, :first_name => params[:user][:first_name], :last_name => params[:user][:last_name], :email=>params[:user][:email], :password => params[:user][:password], :password_confirmation => params[:user][:password_confirmation], 
:is_admin => true, :account_status_id => 2,description: params[:user][:description]
                     cookies[:message] = "success";
                     if user.save(validate: false)
                          healthservice = UserHealthcoach.new(user_id: user.id,healthcoach_type: params[:healthcoach_type])
                          if healthservice.save 
                             cookies[:message] = "success";
                             SendNotification.send_adminaccount_activation_notification(user.email,user.id,params[:user][:password])
                          else
                             cookies[:message] = "failure";
                          end
 
                     else
                            cookies[:message] = "failure";
 
                     end
                    redirect_to  healthcoach_index_path
                   # render  'helathcoach/#{user.id}/basic_info/'

                   # redirect_to new_user_invitation_path
                    
                end
              # redirect_to new_admin_path 
        
	end
end
