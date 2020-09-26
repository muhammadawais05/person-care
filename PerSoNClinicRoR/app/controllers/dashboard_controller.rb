class DashboardController < ApplicationController
	# before_action :check_admin_user,
	def index
                if current_user.is_superadmin == true
                  @members = User.where("is_admin = ?", 'false').order('screen_name asc')
                else
                  @members = User.where("is_admin = ? AND healthcoach_user_id = ?  and healthcoach_indicator = ?", 'false', current_user.id,1).order('screen_name asc')
                end

	       if current_user.is_superadmin == true
                    @patient_wall = Wall.where("parent_id is null")
                else
                    @patient_wall = Wall.where("parent_id is null AND from_user_id NOT IN (?) and healthcoach_indicator=? and healthcoach_user_id = ?", User.where(is_admin: true).pluck(:id),1, current_user.id)
                end
               
                # @patient_forums = Forums.where("parent_id is null AND from_user_id NOT IN (?)", User.where(is_admin: true).pluck(:id))
		@abuse_messages = @abuse = Abuse.all.order("created_at DESC")

              # if current_user.is_superadmin == true
                   @patient_forums = Forum.where("parent_id is null AND from_user_id NOT IN (?)", User.where(is_admin: true).pluck(:id)).order('created_at DESC')
                   @patient_forums_commented = Forum.where("parent_id is null AND from_user_id NOT IN (?)", User.where(is_admin: true).pluck(:id)).order('comment_count DESC')
                   @patient_forums_favourite = Forum.where("parent_id is null AND from_user_id NOT IN (?)", User.where(is_admin: true).pluck(:id)).order('like_count DESC')
              # else
               #    @patient_forums = Forum.where("parent_id is null AND from_user_id NOT IN (?) and healthcoach_indicator=? and healthcoach_user_id = ?", User.where(is_admin: true).pluck(:id),1, current_user.id).order('created_at DESC')
              #     @patient_forums_commented = Forum.where("parent_id is null AND from_user_id NOT IN (?) and healthcoach_indicator=? and healthcoach_user_id = ?", User.where(is_admin: true).pluck(:id),1, current_user.id).order('comment_count DESC')
             #      @patient_forums_favourite = Forum.where("parent_id is null AND from_user_id NOT IN (?) and healthcoach_indicator=? and healthcoach_user_id = ?", User.where(is_admin: true).pluck(:id),1, current_user.id).order('like_count DESC')
             # end
               if current_user.is_superadmin == true
                 @messages = Wall.where(shared_with: "admin").order("created_at DESC")
               else
                 @messages = Wall.where("shared_with = 'admin' AND healthcoach_indicator =?  and healthcoach_user_id = ?",1, current_user.id).order("created_at DESC")
               end
	end
end
