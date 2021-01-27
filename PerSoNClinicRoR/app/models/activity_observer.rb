class ActivityObserver < ActiveRecord::Observer
  def after_create(activity)
    wall_post = Wall.where(:id => activity.wall_id).first

    # If activity is a comment, get the parent post on which this comment is made
    if wall_post.shared_with.blank?
      comment_post = wall_post
      wall_post = Wall.where(:id => wall_post.parent_id).first
    end

    # Get the owner of the post on which the activity is initiated
    post_owner = User.where(:id => wall_post.from_user_id).first

    users_to_notify = []

    case wall_post.shared_with
    when "all"
      users_to_notify = User.joins(:user_circle_roles).where("user_circle_roles.circle_id = ? AND users.account_status_id = 1 AND users.id != ?", wall_post.circle_id, activity.user_id)
    when "specific users"
      users = User.joins(:user_walls).where("user_walls.wall_id = ? AND users.account_status_id = 1 AND users.id != ?", wall_post.id, activity.user_id)
      users_to_notify = users if users.present?
      if activity.user_id != wall_post.from_user_id
        users_to_notify <<  User.where(:id => wall_post.from_user_id, :account_status_id => 1).first
      end
    end

    android_users = []
    ios_users = []

    users_to_notify.each do |user|
      Notification.create(:activity_id => activity.id, :user_id => user.id, :read => false) unless user.id.blank?
      notification_count = user.notifications.unread.count
      next if notification_count < 1 
 
      # Get the user who initiated the activity
      initiator = User.where(:id => activity.user_id).first
      message = get_full_name(initiator)

      #activity_type = ActivityType.where(:id => activity.activity_type_id).first
      case activity.activity_type_id
      when 1
      #when "New Post"
        message = message + " shared a new post"       
      when 2
      #when "Comment"
	comment = comment_post.content
	if initiator.id == post_owner.id
	   message = message + " commented on " + ((initiator.gender == "Male") ? "his" : "her") + " own post: " + '"' + comment + '"'
        else
	  if user.id == post_owner.id
	    message = message + " commented on your post: " + '"' + comment + '"' 
	  else
	    message = message + " commented on " + get_full_name(post_owner) + "'s post: " + '"' + comment + '"'
	  end
        end
      when 3
      #when "Like"
      if initiator.id == post_owner.id
           message = message + " liked " + ((initiator.gender == "Male") ? "his" : "her") + " own post"
        else
	  if user.id == post_owner.id
	    message = message + " liked your post"
	  else
            message = message + " liked " + get_full_name(post_owner) + "'s post"
	  end
        end
      end 
      
      user.user_device_datas.each do |device|
        if device.device_type == "android"
	  android_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message})
	else
	  ios_users.push({:user_id => user.id, :registration_id => device.registration_id, :message => message, :badge => notification_count})
	end
      end
    end
    SendNotification.send_notifications_to_android(android_users)
    SendNotification.send_notifications_to_ios(ios_users)
  end

  def get_full_name(user)
    return user.first_name + user.last_name.to_s
  end
end
