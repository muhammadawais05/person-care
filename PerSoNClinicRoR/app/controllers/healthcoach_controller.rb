class HealthcoachController < ApplicationController
require 'bcrypt'
  def index
    cond = " is_admin = true AND users.id != 1"
    cond += " and CASE WHEN users.screen_name is null THEN email ELSE screen_name END ilike '%#{params[:search]}%'" if params[:search].present?
    @members = User.get_users_with_pagination current_user, params[:page], cond
    session[:user_id] =  nil
    cookies[:module_name] = "user" 
    cookies[:start_time] = nil
    cookies[:location] = nil
    respond_to do |format|
      format.js
      format.html
    end
  end

        def members
                 @mem = User.where("is_admin = ? AND healthcoach_user_id = ? ", 'false', params[:id]).order('screen_name asc')
                 respond_to do |format|
			format.js
		end
         end

          #def member_audit
	#	end_dates = Time.now.in_time_zone(current_user.time_zone).to_date 
	#	start_dates = end_dates - 10.days 
	# 	@audit_mem = Audit.where("user_id = ? AND to_char(DATE(created_at), 'YYYY-MM-DD')  BETWEEN ? AND ? ", params[:id],start_dates,end_dates).order('created_at DESC')
         #  end

	def basic_info
                #@user = User.where(id: params[:id]).first
                @user = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where(:id => params[:id]).first
                #@circle = @user.user_circle_roles.first.circle
                @healthcoach = UserHealthcoach.where(user_id: params[:id])
                respond_to do |format|
			format.js
		end
                #@auditinsert = audit_user('basic_info',@user.id)
          end 

         def audit_user(location,userid)
              if (session[:user_id] != nil) then
                         start_time = Time.parse(cookies[:start_time])
                         total_seconds = Time.now - start_time
                         minutes = ((total_seconds % 3600) / 60).to_i
		         @audit_insert = Audit.new( user_id: session[:user_id],module_name:  cookies[:module_name], start_time:  cookies[:start_time],end_time: Time.now,location:  cookies[:location],created_at: Time.now,updated_at: Time.now,parent_start_time: Time.now,healthcoach_user_id: current_user.id,spent_minutes: minutes)
		         @audit_insert.save() 
                         cookies[:start_time] = Time.now
			 session[:user_id] = userid
                         cookies[:location] = location
                 else
			 cookies[:start_time] = Time.now
			 session[:user_id] = userid
                         cookies[:location] = location
                 end
               return 'success'
         end

	def user_details
		@user = User.where(id: params[:id]).first
                @helathcoachuser = UserHealthcoach.where(:user_id => params[:id])
	 	respond_to do |format|
			format.js
		end
	 end 

	def set_status
		@user = User.unscoped.where(:id => params[:id]).first
		account_status_id = params[:status] == "active" ? AccountStatus.active_id : AccountStatus.deactive_id
		@user.update_attribute(:account_status_id, account_status_id)
		@user.deliver_account_status_details
		respond_to do |format|
			format.js
		end
	end
         
        def healthcoach_status
          user = User.unscoped.where(:id => params[:id]).first
          user.update_attributes(health_coach_invited: 1,healthcoach_user_id: current_user.id)
		      user.send_heathcoach_notification(user.email,user.id)
          respond_to do |format|
            format.js {redirect_to basic_info_healthcoach_path(:id => user.id), turbolinks: false}
          end
	      end
        
       def set_healthcoach
                @user  = User.unscoped.where(:id => params[:id]).first
                @user.update_attributes(health_coach_invited: 0,healthcoach_indicator: 1)		 
                respond_to do |format|
			format.html
		end
	end
       def set_accountactivation
                @user  = User.unscoped.where(:id => params[:id]).first
                @user.update_attributes(account_status_id: 1)  
                respond_to do |format|
                      format.html
               end
      end

        def weight_logs         
          @user = User.where(id: params[:id]).first  
          @weightlogs = WeightLog.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id).order("created_at DESC")
         # @auditinsert = audit_user('weight_logs',@user.id)
        end

	def change_status
		@user = User.unscoped.where(:id => params[:id]).first
		account_status_id = params[:status] == "active" ? AccountStatus.active_id : AccountStatus.deactive_id
		@user.update_attribute(:account_status_id, account_status_id)
		@user.deliver_account_status_details
		respond_to do |format|
			format.js
		end
	end

	def set_profile
		@user = User.where(:invitation_token => params[:token]).first
		respond_to do |format|
			format.html
		end
	end

	def edit_profile
		@user = User.where(:invitation_token => params[:token]).first
		respond_to do |format|
			format.html
		end
	end

	def update_profile
		@user = User.where(:invitation_token => params[:token]).first
		if @user.update(user_params)
			@user.deliver_invitation
			redirect_to show_profile_users_path(:token => @user.invitation_token)
		else
			redirect_to edit_profile_users_path(:token => @user.invitation_token)
		end
	end

	def show_profile
		@user = User.where(:invitation_token => params[:token]).first
		respond_to do |format|
			format.html
		end
	end

	def edit
		@user = current_user
		respond_to do |format|
			format.html
		end
	end

	def update
		@user = current_user
		if @user.update(user_params)
			flash[:notice] = 'User updated successfully &nbsp;'
			
		else
			flash[:alert] = 'User can not be uptate. &nbsp;'
		end
		redirect_to edit_user_path(current_user.id)
	end

       


def editadmin_old
    user = User.where(:id => params[:id])
    user.update_all( screen_name: params[:user][:screen_name], age_group: params[:user][:age_group],gender: params[:user][:gender],encrypted_password: params[:user][:password],phone: params[:user][:phone])
    unless params[:user][:avatar].blank?
      @user.update_all(avatar: params[:user][:avatar],encrypted_password: params[:user][:password])
   end
   flash[:success] = 'User updated successfully &nbsp;'
   #respond_to do |format|
   #format.js
   #end
   redirect_to healthcoach_index_path
end

  def editadmin
           @user = User.where(:id => params[:id])
               # user = @user.update_attributes(health_coach_invited: 0,healthcoach_indicator: 1)
                  my_password = BCrypt::Password.create( params[:user][:encrypted_password])
                  @healthcoach = UserHealthcoach.where(:user_id => params[:id])
                 if UserHealthcoach.where(:user_id => params[:id]) != nil
                    @healthcoach.each do |heal|
                         UserHealthcoach.destroy(heal.id)
                   end
                 end
                 healthservice = UserHealthcoach.new(user_id: params[:id],healthcoach_type: params[:user][:healthcoach_type])
                 if healthservice.save 
                  @user.update_all( screen_name: params[:user][:screen_name], age_group: params[:user][:age_group],gender: params[:user][:gender],phone: params[:user][:phone],focus: params[:user][:focus],licenses_and_certifications: params[:user][:licenses_and_certifications], clinical_approaches: params[:user][:clinical_approaches], years_of_experience: params[:user][:years_of_experience] ,description: params[:user][:description])
                    unless params[:user][:encrypted_password].blank?
                     @user.update_all(encrypted_password: my_password)
                    end
                  unless params[:user][:avatar].blank?
                  @user.update_all(avatar: params[:user][:avatar])
                  end
                end 
                @user = User.where(id: params[:id]).first
            if @user.account_status_id == 1
               SendNotification.send_email_notification(@user.email,current_user.id)
            end
            flash[:notice] = 'User updated successfully'         
        #redirect_to basic_info_healthcoach_path(:id => params[:id])
          respond_to do |format|
            format.js {redirect_to basic_info_healthcoach_path(:id => params[:id]), turbolinks: false}
          end   
    end


   def destroy
        @user = User.where(:healthcoach_user_id => params[:id])
         user = @user.update_all(health_coach_invited: 0,healthcoach_indicator: 0,healthcoach_user_id: 0)
         User.delete(params[:id])
        flash[:success] = "User has been deleted successfully"
        redirect_to healthcoach_index_path
    end



	private

	def user_params
      params.require(:user).permit(:id,:healthcoach_indicator)
    end
end
