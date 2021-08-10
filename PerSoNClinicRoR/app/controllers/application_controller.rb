class ApplicationController < ActionController::Base
	# Prevent CSRF attacks by raising an exception.
	# For APIs, you may want to use :null_session instead.
        #before_filter :update_activity_time, if: :devise_controller?
        #before_filter :session_expiry, if: :devise_controller?
        before_action :update_activity_time, if: :devise_controller?
	#protect_from_forgery with: :exception
        protect_from_forgery with: :null_session
	before_action :configure_permitted_parameters, if: :devise_controller?
	before_action :authenticate_user!, unless: :devise_controller?
	before_action :check_admin_user, unless: :devise_controller?
	before_action :doorkeeper_unauthorized_render_options

      def session_expiry
         unless session[:expires_at].blank?
            session[:expires_at] = Time.now + 1*60
         end
         get_session_time_left
         unless @session_time_left > 0
          # flash[:success] = "Your session has timed out"
           #flash.now[:error] = "Your session has timed out. Please log back in."
           #sign_out
          destroy_session_path(current_user)
         end
        flash[:success] = "Your session"
     end


     def get_session_time_left 
        puts session[:expires_at]
        #puts Time.parse(session[:expires_at])
        puts  Time.now
        expire_time = Time.parse(session[:expires_at])  # || Time.now  
        @session_timeleft = expire_time - Time.now
        @session_time_left = ((@session_timeleft % 3600) % 60).to_i
        #puts  @session_time_left
      end

       def update_activity_time
        session[:expires_at] =  Time.now + 1*60 
            # 1.minutes.from_now
        puts session[:expires_at]
       end

   def setup_calendar
      @current_user_id = current_user.id
      @current_date = calendar_current_date
      @calender_type = params[:calender_type] || "day"
      @mobile_app = params[:mobile_app] || false
      @meetings = load_meetings
   end

	protected

   def calendar_current_date
      params[:current_date]&.to_datetime || Time.now
   end

   def load_meetings
      meetings = current_user.is_superadmin ? Meeting.all : current_user.meetings

      case @calender_type
         when "day"
            meetings.limit_day(@current_date)
         when "month"
            meetings.limit_month(@current_date)
         end
   end

	def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:email, :password, :screen_name, :is_admin, :account_status_id, :password_confirmation])
    devise_parameter_sanitizer.permit(:accept_invitation, keys: [:email, :password, :password_confirmation, :invitation_token])
    devise_parameter_sanitizer.permit(:accept_invitation_healthcoach, keys: [:email, :password, :password_confirmation, :invitation_token])
    devise_parameter_sanitizer.permit(:invite, keys: [:email, :screen_name, :first_name, :last_name, :gender, :age_group, :city, :state, :location, :account_status_id,:healthcoach_indicator,:healthcoach_user_id])
	end

	def check_admin_user
		# unless current_user.is_admin
		#	sign_out current_user
		#	redirect_to new_user_session_path, alert: "Only admin can login"
		# end
                if current_user.is_admin == true and current_user.account_status_id != 1 then
                    sign_out current_user
                    redirect_to new_user_session_path, alert: "Your are an Inactive user "
                elsif current_user.is_admin == false
                        sign_out current_user
                        redirect_to new_user_session_path, alert: "Only admin can login"
                end

                
	end
end
