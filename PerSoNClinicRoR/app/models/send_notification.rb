class SendNotification
  include ApplicationHelper

  class << self
    def send_custom_notification(message)
      unless message.blank?
        my_logger.info "======================================= #{Time.now} ================================================"
        my_logger.info "Sending custom notification message to all users"
        my_logger.info "tsetseerse"


	self.categorise_users_admin(message)
        self.send_notifications_to_android(@android_users)
        self.send_notifications_to_ios(@ios_users)
      end
    end
    handle_asynchronously :send_custom_notification

    def send_original_notification
      self.send_notifications_to_all_users_admin
    end
    handle_asynchronously :send_original_notification

    def send_notifications_to_users
      self.send_notifications_to_all_users
    end
    handle_asynchronously :send_notifications_to_users

    def email_excel_report
      MailNotifier.email_excel_report.deliver
     end
    handle_asynchronously :email_excel_report

   def email_pain_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)
      MailNotifier.email_pain_report(email,start_date1,end_date1,current_user_id,healthcoach_ind).deliver
   end
   handle_asynchronously :email_pain_report

    def email_depression_report(email,start_date1,end_date1,uid,healthcoach_ind)
     MailNotifier.email_depression_report(email,start_date1,end_date1,uid,healthcoach_ind).deliver
   end
   handle_asynchronously :email_depression_report

   def email_weightlog_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)
      MailNotifier.email_weightlog_report(email,start_date1,end_date1,current_user_id,healthcoach_ind).deliver
     end
     handle_asynchronously :email_weightlog_report

    def send_account_activation_notification(email,id,language)
        if language == 'es'
          MailNotifier.send_account_activation_toes_user(email,id).deliver
        else
          MailNotifier.send_account_activation_to_user(email,id).deliver
        end
     end
     handle_asynchronously :send_account_activation_notification

     def send_patient_attached_notification(email, screen_name)
        MailNotifier.send_patient_attached_to_healthcoach(email, screen_name).deliver
     end
     handle_asynchronously :send_patient_attached_notification

     def send_patient_removed_notification(email, screen_name)
      MailNotifier.send_patient_removed_notification(email, screen_name).deliver
     end
     handle_asynchronously :send_patient_removed_notification

     def send_hc_added_notification(email, old_hc_screen_name, new_hc_screen_name)
      MailNotifier.send_hc_added_notification(email, old_hc_screen_name, new_hc_screen_name).deliver
     end
     handle_asynchronously :send_hc_added_notification

     def send_payment_success_notification(email, pdf_url)
        MailNotifier.send_payment_success_to_user(email, pdf_url).deliver
     end
     handle_asynchronously :send_payment_success_notification

     def send_patient_account_activation_notification(email, token, language)
        if language == 'es'
          MailNotifier.send_patient_account_activation_toes_user(email, token).deliver
        else
          MailNotifier.send_patient_account_activation_to_user(email, token).deliver
        end
     end
     handle_asynchronously :send_patient_account_activation_notification

    def send_adminaccount_activation_notification(email,id, password)
       MailNotifier.send_account_activation_to_admin(email,id, password).deliver
     end
     handle_asynchronously :send_adminaccount_activation_notification

    def send_email_to_health(email,id,user_id)
       MailNotifier. send_email_to_health(email,id,user_id).deliver
     end
     handle_asynchronously :send_email_to_health

    def send_email_to_disablehealth(id,user_id)
       MailNotifier. send_email_to_disablehealth(id,user_id).deliver
     end
     handle_asynchronously :send_email_to_disablehealth

   def send_email_notification(email,current_user_id)
       MailNotifier.send_email_notification(email,current_user_id).deliver
     end
     handle_asynchronously :send_email_notification

    def send_email_superadmin(current_user_id)
       MailNotifier.send_email_superadmin(current_user_id).deliver
     end
     handle_asynchronously :send_email_superadmin

    def emailnotification_forum(toemail,fromuser,topic)
      MailNotifier.emailnotification_forum(toemail,fromuser,topic).deliver
   end
   handle_asynchronously :emailnotification_forum

   def emailnotification_wall(toemail,fromuser)
      MailNotifier.emailnotification_wall(toemail,fromuser).deliver
   end
   handle_asynchronously :emailnotification_wall

    def email_user_reject(id)
     MailNotifier.email_user_reject(id).deliver
    end
    handle_asynchronously :email_user_reject

  end




  def self.my_logger
    @@my_logger = Logger.new("#{Rails.root}/log/notifications/notification-#{Date.today}.log")
  end

  def self.send_notifications_to_all_users
    my_logger.info "======================================= #{Time.now} ================================================"
    categorise_users(nil)
    send_notifications_to_android(@android_users)
    send_notifications_to_ios(@ios_users)
  end

 def self.send_notifications_to_all_users_admin
    my_logger.info "======================================= #{Time.now} ================================================"
    categorise_users_admin(nil)
    send_notifications_to_android(@android_users)
    send_notifications_to_ios(@ios_users)
  end




def self.send_notifications_to_android(android_users)
    fcm = FCM.new(ENV['fcm_key'])
    android_users.each do |user|
       unless user[:message].blank?
            puts "testandroid"
	    registration_ids= [user[:registration_id]] # an array of one or more client registration tokens
            puts registration_ids
	    options = {data: {message: user[:message]},sound: 'true',priority: 'high'}
	    response = fcm.send(registration_ids, options)
            puts response
              my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}| device :android | token: #{user[:registration_id]} | response: #{response}"

            #my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}"
             #resjson = response.to_json
             #puts resjson
            #res = resjson.success
           # puts res
           #if response.success == "1"
           # my_logger.info "Notification successfully pushed through! Results #{response.success} succeded, #{response.failure}  failed"
          #else
         #    my_logger.error "Unable to send android notification to user_id #{user[:user_id]} => #{e.message}"
        #  end
       end
      end
  end



def self.send_notifications_to_ios(ios_users)
    fcm = FCM.new(ENV['fcm_key'])
    puts "test"
    ios_users.each do |user|
    unless user[:message].blank?
    puts "testios"

	    registration_ids= [user[:registration_id]]

	    options = {notification: {body: user[:message],sound: 'true', badge: user[:badge]},priority: 'high'}
	    response = fcm.send(registration_ids, options)
            #puts response
            my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}| device :IOS | token: #{user[:registration_id]} | response: #{response}"
            #if response == "success"
            # my_logger.info "Notification successfully pushed through! succeded"
            #else if response == "failure"
            #  my_logger.info "Notification successfully pushed through! failed"
            #else
            #  my_logger.error "Unable to send android notification to user_id #{user[:user_id]} => #{e.message}"
            #end
       end
      end
  end

  def self.send_notifications_to_android1(android_users)
    android_app = create_android_app
    android_users.each do |user|
      unless user[:message].blank?
        notification = android_app.notifications.create(
          destinations: [user[:registration_id]],
          data: { message: user[:message] }
        )
	my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}"
        if notification.save
	  begin
	    android_app.push_notifications
	    notification.reload
	    my_logger.info "Notification successfully pushed through! Results #{notification.results.success} succeded, #{notification.results.failed} failed"
          rescue => e
	    my_logger.error "Unable to send android notification to user_id #{user[:user_id]} => #{e.message}"
	  end
	else
	  my_logger.error notification.errors.full_messages
	end
      end
    end
  end

  def self.send_notifications_to_ios1(ios_users)
    ios_app = create_ios_app
    ios_users.each do |user|
      unless user[:message].blank?
        notification = ios_app.notifications.create(
          destinations: [user[:registration_id]],
          data: { aps: { alert: user[:message], sound: 'true', badge: user[:badge] } }
        )
        my_logger.info "user_id : #{user[:user_id]} | message: #{user[:message]}"
        if notification.save
	  begin
            ios_app.push_notifications
	    notification.reload
	    my_logger.info "Notification successfully pushed through!. Results #{notification.results.success} succeded, #{notification.results.failed} failed"
 	  rescue => e
	    my_logger.error "Unable to send ios notification to user_id #{user[:user_id]} => {e.message}"
	  end
        else
	  my_logger.error notification.errors.full_messages
	end
      end
    end
  end

  def self.create_android_app
    app = RailsPushNotifications::GCMApp.find_by_gcm_key(gcm_api_key)
    if app.blank?
      app = RailsPushNotifications::GCMApp.new
      app.gcm_key = gcm_api_key
      app.save
    end
    return app
  end

  def self.create_ios_app
    app = RailsPushNotifications::APNSApp.first
    if app.blank?
      app = RailsPushNotifications::APNSApp.new
      app.apns_dev_cert = File.read('config/apn/DevPemFile.pem')
      app.apns_prod_cert = File.read('config/apn/ProdPemFile.pem')
      app.sandbox_mode = false
      app.save
    end
    return app
  end

  def self.categorise_users_admin(custom_message)
    @android_users = []
    @ios_users = []
    users = User.all.order("id ASC")
    users.each do |user|
      if custom_message
        message = custom_message
      #else
        #message = user.get_user_notification
      #end

      Notification.create(:activity_id => nil, :user_id => user.id, :read => false) unless message.nil?
      notification_count = user.notifications.unread.count
      user.user_device_datas.each do |device|
        if device.device_type == "android"
          #my_logger.info "==========android========================= #{user.id} ================================================"

          @android_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message})
        else

           #my_logger.info "==========ios========================= #{user.id} ================================================"

          @ios_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message, :badge => notification_count})
        end
        end
      end
    end
  end


 def self.categorise_users(custom_message)
    @android_users = []
    @ios_users = []
    users = User.all.order("id ASC")
    users.each do |user|
     usertime=Time.now.in_time_zone(user.time_zone)
      if custom_message
        message = custom_message
      else
        message = get_user_notification_timezone(user.id,usertime.to_date,user.smoking_module) #"smoking  data"
      end
     # usertime = Time.now.in_time_zone(user.time_zone)
      puts usertime
      if(usertime.to_s(:time) == "07:50" ||usertime.to_s(:time) == "15:50")
      Notification.create(:activity_id => nil, :user_id => user.id, :read => false) unless message.nil?
      notification_count = user.notifications.unread.count
      user.user_device_datas.each do |device|
        if device.device_type == "android"
          @android_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message})
        else
          @ios_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message, :badge => notification_count})      end
       end
      end
    end
  end



   def self.inactive_healthcoach
             @users  = User.where("is_admin = ?", 'false').order('screen_name asc')
             @users.each do |user|
               @userpay  = UserPayment.unscoped.where(:user_id => user.id).order("id").last
                unless @userpay.blank?
                   if(@userpay.subs_end_date < Time.now)
                    user.update_attributes(health_coach_invited: 0,healthcoach_indicator: 0)
                   end
                end
             end
     end



def self.get_user_notification_timezone(id,currentdate, moduleaccess)
if (moduleaccess==1)
        goal_setting = GoalSetting.where("user_id=?",id).first
        unless goal_setting.blank?
            start_date = goal_setting.goal_start_date
            end_date = goal_setting.goal_end_date
            if start_date.to_date > currentdate #Date.today
                msg = "Your PerSoN goals are going to start in #{(start_date.to_date - currentdate).to_i} day(s)"
            elsif start_date.to_date == currentdate
                msg = "Your goals are starting today. Your goal is to smoke no more than #{UserDrugData.totay_target(goal_setting)} cigarette(s) today. Good luck!"
            elsif start_date.to_date < currentdate && end_date.to_date >= currentdate
                 msg = "Your goal is to smoke no more than #{UserDrugData.totay_target(goal_setting)} cigarette(s) today. Good luck!"

            else
                msg = nil
            end
        else
            msg = nil
        end
        else
       msg =  nil
      end
   msg
 end

end
