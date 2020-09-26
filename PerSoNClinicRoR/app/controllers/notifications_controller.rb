class NotificationsController < ApplicationController
  def index
  end

	def create
		# users = User.all

	  	# users.each do |user|
	  		if params[:noti_type] == "custom"
	  			if params[:message].blank?
	  				flash[:alert] = "Notification message can't be blank. &nbsp;"
	  			else
	  				flash[:success] = "Notifications sent successfully &nbsp;"
	  				SendNotification.send_custom_notification(params[:message])
	  			end
	  		else
	  			# notification = user.get_user_notification
	  			flash[:success] = "Notifications sent successfully &nbsp;"
	  			SendNotification.send_original_notification
	  		end

	  		# unless notification.blank?
	  		# 	user.user_device_datas.each do |device|
	  		# 		if device.device_type == "android"
	  		# 			SendNotification.send_notifications_to_android(device.registration_id, notification)
	  		# 		else
	  		# 			SendNotification.send_notifications_to_ios(device.registration_id, notification)
	  		# 		end
	  		# 	end
	  		# end
	  	# end
	    # android_app = RailsPushNotifications::GCMApp.find_by_gcm_key(gcm_api_key)
	    # android_app.push_notifications
	    # ios_app = RailsPushNotifications::APNSApp.first
	    # ios_app.push_notifications

		redirect_to notifications_path
	end
end