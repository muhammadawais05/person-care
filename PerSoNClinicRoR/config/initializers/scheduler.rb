#
# config/initializers/scheduler.rb
require 'rufus-scheduler'

# Let's use the rufus-scheduler singleton
#


# Awesome recurrent task...

# For production

s = Rufus::Scheduler.singleton


s.cron '00 08 * * * America/New_York' do
   SendNotification.email_excel_report    
end

s.cron '00 16 * * * America/New_York' do
   SendNotification.email_excel_report    
end


s.cron '00 08 * * * America/New_York' do
   SendNotification.inactive_healthcoach    
end

s.every '1m' do   
    SendPainnotification.send_painnotifications_to_users_timezone 
end
 
sch = Rufus::Scheduler.new
sch.every '1m' do
 SendNotification.send_notifications_to_users 
end


scheduler = Rufus::Scheduler.new
scheduler.every '1m' do
 SendDepressionnotification.send_depressionnotifications_to_users  
end


