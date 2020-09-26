class CirclesController < ApplicationController
	def members
		@members = UserCircleRole.where(circle_id: params[:circle_id])
		respond_to do |format|
			format.js
		end
                 if (session[:user_id] != nil) then
		         start_time = Time.parse(cookies[:start_time] )
                         total_seconds = Time.now - start_time
                         minutes = ((total_seconds % 3600) / 60).to_i
		         @audit_insert = Audit.new( user_id: session[:user_id],module_name:  cookies[:module_name], start_time:  cookies[:start_time],end_time: Time.now,location:  cookies[:location],created_at: Time.now,updated_at: Time.now,parent_start_time: Time.now,healthcoach_user_id: current_user.id,spent_minutes: minutes)
                         cookies[:start_time] = Time.now
			 #session[:user_id] = @members.user_id
                         cookies[:module_name] = "user"
                         cookies[:location] = "circles_info" 
                 else
			 cookies[:start_time] = Time.now
			 #session[:user_id] = @members.user_id
                         cookies[:module_name] = "user"
                         cookies[:location] = "circles_info" 
                 end
	end

end
