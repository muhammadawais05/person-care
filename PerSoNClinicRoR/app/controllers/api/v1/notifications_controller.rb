class Api::V1::NotificationsController < Api::V1::BaseController
 
  def reset_notification_count
    begin  
      current_user.notifications.unread.update_all(:read => true) 
      render :json => {status: "success", code: 200,  message: "Notification count reset successfully", meta:nil, data:nil}
    rescue => e
      Rails.logger.error "Notification count for user_id #{current_user.id} could not be reset: #{e.message}"
      render :json => {status: "failure", code: 500, message: "Internal Server Error", meta:nil, data:nil}
    end
  end

  def get_notification_count
    count = current_user.notifications.unread.count
    render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: {unread_count:count}}
  end

end

