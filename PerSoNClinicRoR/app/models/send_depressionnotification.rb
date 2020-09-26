class SendDepressionnotification 
include ApplicationHelper
 
  class << self   

     def send_depressionnotifications_to_users 
      self.send_depressionnotifications_to_all_users 
    end
    handle_asynchronously :send_depressionnotifications_to_users 

    def email_depression_report(email,start_date1,end_date1,uid,healthcoach_ind)      
     MailNotifier.email_depression_report(email,start_date1,end_date1,uid,healthcoach_ind).deliver
   end
   handle_asynchronously :email_depression_report  

   def email_depression_result_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)      
      MailNotifier.email_depression_result_report(email,start_date1,end_date1,current_user_id,healthcoach_ind).deliver
   end
   handle_asynchronously :email_depression_result_report

   def email_latitude(error_message,error_subject,current_user_id)          
      MailNotifier.email_latitude(error_message,error_subject,current_user_id).deliver
   end
   handle_asynchronously :email_latitude

  end

  def self.my_logger
    @@my_logger = Logger.new("#{Rails.root}/log/notifications/depressionnotification-#{Date.today}.log")
  end
  
  

 def self.send_depressionnotifications_to_all_users 
    my_logger.info "======================================= #{Time.now} ================================================"    
    categorise_users_timezone(nil)
    send_depnotifications_to_android(@android_users)
    send_depnotifications_to_ios(@ios_users)
  end


 def self.send_depnotifications_to_android(android_users) 
   #require 'json'
    fcm = FCM.new("AIzaSyA5XHTwJf5-MuQzSCoeL1UkCPIzSTfSftQ")     
    android_users.each do |user|
       unless user[:message].blank?
            #puts "testandroid"
	    registration_ids= [user[:registration_id]] # an array of one or more client registration tokens
           # puts registration_ids
	    options = {data: {message: user[:message]},sound: 'true',priority: 'high'}
	    response = fcm.send(registration_ids, options) 
             my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}| device :android | token: #{user[:registration_id]} | response: #{response}"  
         
           #if response.success == "1"
            my_logger.info "Notification successfully pushed through! Results succeded" 
          #else
         #    my_logger.error "Unable to send android notification to user_id #{user[:user_id]} => #{e.message}"
        #  end
       end
      end    
  end

 def self.send_depnotifications_to_ios(ios_users)    
    fcm = FCM.new("AAAAlRgB1AM:APA91bGfVxuutKx8iXcOYjpbm25wp9eMbRmZNOIxcLJbz3SM6ZX-4fjV14qe86hhPpKo5yArqLwh5dnB4bR3isKuEvmWfOVCHeabKwnlGbaU7HW5H-F5FiT1v-93JgWqrPFb8kM8-vtJ")  
    #puts "test"      
    ios_users.each do |user|
    unless user[:message].blank?  
    puts "testios"            
	    registration_ids= [user[:registration_id]]
	    options = {notification: {body: user[:message],sound: 'true', badge: user[:badge]},priority: 'high'}
	    response = fcm.send(registration_ids, options) 
           my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}| device :IOS | token: #{user[:registration_id]} | response: #{response}"  
         
             my_logger.info "Notification successfully pushed through! Results Ios succeded"             
       end 
      end    
  end
 

def self.categorise_users_timezone(custom_message)	
    @android_users = []
    @ios_users = []
    users = User.all.order("id ASC")
    users.each do |user|
       usertime=Time.now.in_time_zone(user.time_zone) 
      if custom_message
        message = custom_message
      else     
        message = get_user_depnotifications(user.id,usertime.to_date,user.depression_module)
      end         
       #usertime=Time.now.in_time_zone(user.time_zone)     
       if(usertime.to_s(:time) == "08:10" ||usertime.to_s(:time) == "16:10") 
      Notification.create(:activity_id => nil, :user_id => user.id, :read => false) unless message.nil?
      notification_count = user.notifications.unread.count
		  user.user_device_datas.each do |device|                 
			if device.device_type == "android"
			  @android_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message})
			else
			  @ios_users.push({:user_id => user.id, :registration_id => device.registration_id, :message =>       message, :badge => notification_count})  
			end
		   
              end
       end
            
    end
end

 def self.get_user_depnotifications(id,depdate,dep_modaccess) 
        if (dep_modaccess == 1)  
	 dep = DepressionWidget.where("depression_date = ? AND user_id = ?",   depdate, id).first
	 if dep.blank? 
		 msg = "Please log your mood."
	 else
		 msg = nil
	 end
       else
              msg = nil
         end
	msg
  end

end
