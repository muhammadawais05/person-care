class MailboxController < ApplicationController
  def inbox
  	# @messages = Wall.where(shared_with: "admin").order("created_at DESC")
        if current_user.is_superadmin == true
              @messages = Wall.where(shared_with: "admin").order("created_at DESC")
        else
          msg_cond = " (shared_with = 'specific users' or shared_with = 'admin') or (walls.parent_id is not null and shared_with is null)"
              @messages = Wall.where("(shared_with = 'admin' or shared_with = 'specific users' or (walls.parent_id is not null and shared_with is null)) AND healthcoach_indicator =?  and healthcoach_user_id = ?",1, current_user.id).order("created_at DESC")
        end
  end

  def abuse
       if current_user.is_superadmin == true
  	  @abuse = Abuse.all.order("created_at DESC")
       else
          #@abuse = Abuse.where("user_id IN (?)", User.where("healthcoach_user_id = ?",current_user.id))
          @abuse = Abuse.joins("INNER JOIN  users  on  abuses.user_id = users.id").select("abuses.*").where("users.healthcoach_user_id = ?",current_user.id)
       end
  end

  def abuse_action
  	@wall = Wall.where(id: params[:wall_id]).first
    @wall.update_attributes(is_abuse_action_taken: true, abuse_action_taken_by: current_user.id, abuse_action: params[:abuse_action], abuse_action_taken_at: Time.now)
    Abuse.where(wall_id: params[:wall_id]).delete_all
    respond_to do |format|
    	format.js
    end
  end

 
 def abuse_actions
    @forums = Forum.where(id: params[:forum_id]).first
    @forums.update_attributes(is_abuse_action_taken: true, abuse_action_taken_by: current_user.id, abuse_action: params[:abuse_action], abuse_action_taken_at: Time.now)
    ForumAbuse.where(forum_id: params[:forum_id]).delete_all
    respond_to do |format|
        format.js
    end
  end

 def deleteforum
      @forums =Forum.where(id: params[:id])
      Forum.where(id: params[:id]).delete_all
      Forumattachment.where(forum_id: params[:id]).delete_all
      respond_to do |format|
        format.js
      end
      #redirect_to "/forums"

  end

end
