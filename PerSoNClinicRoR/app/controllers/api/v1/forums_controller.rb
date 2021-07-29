class Api::V1::ForumsController < Api::V1::BaseController
	before_action lambda{ can_manage_circle(params[:circle_id]) }

	def index
		user_forum_ids = UserForum.where("user_id = ?",  current_user.id).pluck(:forum_id)
		forums = Forum.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND (shared_with = 'all') or (walls.parent_id is not null and shared_with is null)" ).order('created_at DESC')
		if forums.blank?
			failure_response("No records found")
		else
			#meta = { total_pages: forums.total_pages}
			success_array_response("Records found", nil, forums, ForumSerializer)
		end
	end

	def check_sha
	  unless params[:sha_key].blank?
	    forum_attachment = Forumattachment.find_by(:sha_key => params[:sha_key])
	    unless forum_attachment.nil?
	      success_response("SHA key found", nil, forum_attachment, ForumattachmentSerializer)
	    else
	      failure_response("SHA key not found")
	    end
	  else
	    failure_response("SHA key cannot be blank")
	  end
	end

	def create
		message = ""
		if params[:parent_id].blank?
			message = "Wrong value for threat_level" unless ["0", "1", "2"].include?(params[:threat_level])
			if message.blank?
				threat_level_id = ThreatLevel.where(:threat_value => params[:threat_level]).first.id
			else
				threat_level_id = nil
			end
		else
			threat_level_id = nil
		end
		if message.blank? 

                         healthcoach_user_id= nil
			 healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id

                        forum = Forum.new( from_user_id: current_user.id, 
						circle_id: params[:circle_id],
                                                topic: params[:topic],  
						content: params[:content],
						shared_with: params[:shared_with],
						parent_id: params[:parent_id],
						location: params[:location],
          					healthcoach_user_id: healthcoach_user_id,
                                                healthcoach_indicator: params[:healthcoach_indicator],
						threat_level_id: threat_level_id)

                        if forum.save
                           if params[:parent_id].blank?
                                 @user = User.where("account_status_id = 1")
                                unless @user.blank?
                                  @user.each do |use|
                                 use.update_attribute(:forum_count, use.forum_count + 1)
                                end
                            end
                         end
                      end

                        unless params[:parent_id].blank?
                              forums = Forum.where(id: params[:parent_id]).first
                              forums.update_attribute(:comment_count, forums.comment_count + 1)
			       @user = User.where(:id => forums.from_user_id).first
                                 unless @user.blank?
                                  SendNotification.emailnotification_forum(@user.email,current_user.screen_name,forums.topic )
                              end
                        end

			if params[:shared_with] == "specific users"
				if params[:user_ids].blank?
					message = "User ids can't be blank for shared with specific users"
				else
					user_ids = params[:user_ids].split(",").map(&:strip).map { |i| i.to_i }
					message = forum.valid_user_forum_data(user_ids)
					if message.blank?
						user_ids.each do |userid|
							forum.user_forums << UserForum.new(circle_id: params[:circle_id], user_id: userid.to_i)
						end
					end
				end
			end
		end

		if params[:content].blank?
			message = "Content can't be blank" if params[:forum_attachments].blank?
		end

		if message.blank?

			if forum.save 
				 unless params[:forums_url_original].blank?
				   forum.forumattachments.create(:forum_id => forum.id, :forums_file_name  => params[:forums_file_name], :forums_content_type => params[:forums_content_type], :forums_file_size => params[:forums_file_size], :forums_url_original => params[:forums_url_original], :forums_updated_at => forum.created_at, :sha_key => params[:sha_key])
				 end
				if forum.parent_id.blank?
					message = "Forum created successfully"
					success_response(message, nil, forum, ForumSerializer)
				else
					message = "Comment created successfully"
					success_response(message, nil, forum, ForumCommentSerializer)
				end
			else
				failure_response(forum.errors.full_messages.join(", "))
			end
		else
			failure_response(message)
		end
	end

	def show
		forum = Forum.where(id: params[:id]).first
		if forum.blank?
			failure_response("No records found")
		else
			unless params[:media_viewed].blank?
			  ForumMediaView.create(:user_id => current_user.id, :forum_id => forum.id) ##we need to change this
			end
			success_response("Records found", nil, forum, ForumSerializer)
		end
	end

       

      def forum_likes 
	    forum_like = ForumLike.where(user_id: current_user.id, forum_id: params[:ID])
	    if forum_like.blank?
	      forum_like = ForumLike.new(user_id: current_user.id, forum_id: params[:ID])
	      if forum_like.save
	      	forum = Forum.where(id: params[:ID]).first
	      	forum.update_attribute(:like_count, forum.like_count + 1)
	      end
	      success_response("Like Added", nil, forum, ForumSerializer)
	    else
	      failure_response("This post was liked already.")
	    end
	end


      def forum_dislikes 
	    forum_dislike = ForumDislike.where(user_id: current_user.id, forum_id: params[:ID])
	    if forum_dislike.blank?
	      forum_dislike = ForumDislike.new(user_id: current_user.id, forum_id: params[:ID])
	      if forum_dislike.save
	      	forum = Forum.where(id: params[:ID]).first
	      	forum.update_attribute(:dislike_count, forum.dislike_count + 1)
	      end
	      success_response("Dislike Added", nil, forum, ForumSerializer)
	    else
	      failure_response("This post was disliked already.")
	    end
	end


       def forum_comment_likes 
	    forum_like = ForumCommentLike.where(user_id: current_user.id, forum_id: params[:ID])
	    if forum_like.blank?
	      forum_like = ForumCommentLike.new(user_id: current_user.id, forum_id: params[:ID])
	      if forum_like.save
	      	forum = Forum.where(id: params[:ID]).first
	      	forum.update_attribute(:like_count, forum.like_count + 1)
	      end
	      success_response("Like Added", nil, forum, ForumSerializer)
	    else
	      failure_response("This post was liked already.")
	    end
	end


       def forum_comment_dislikes 
	    forum_dislike = ForumCommentDislike.where(user_id: current_user.id, forum_id: params[:ID])
	    if forum_dislike.blank?
	      forum_dislike = ForumCommentDislike.new(user_id: current_user.id, forum_id: params[:ID])
	      if forum_dislike.save
	      	forum = Forum.where(id: params[:ID]).first
	      	forum.update_attribute(:dislike_count, forum.dislike_count + 1)
	      end
	      success_response("Dislike Added", nil, forum, ForumSerializer)
	    else
	      failure_response("This post was disliked already.")
	    end
	end

        def forum_comment_abuse
	    abuse = ForumCommentAbuse.where(user_id: current_user.id, forum_id: params[:ID])
	    if abuse.blank?
	      abuse = ForumCommentAbuse.new(user_id: current_user.id, forum_id: params[:ID])
	      if abuse.save
	      	forum = Forum.where(id: params[:ID]).first
                if forum.abuse_count.blank?
	      	  forum.update_attribute(:abuse_count, 1)
                else
                  forum.update_attribute(:abuse_count, forum.abuse_count + 1)
                end
	      end
	      success_response("Abuse report sent", nil, forum, ForumSerializer)
	    else
	      failure_response("You have already reported abuse this Forum")
	    end
	end


     

        def forum_most_favorites
              forum = Forum.all.order("like_count DESC")
               if forum.blank?
                  failure_response("There is no record.")
               else
                  success_response("Most Favorites", nil, forum, ForumSerializer)
               end
        end


        def forum_most_comments
              forum = Forum.all.order("comment_count DESC")
              if forum.blank?
                  failure_response("There is no record.")
              else
                  success_response("Most Commented", nil, forum, ForumSerializer)
              end
        end
       


	def high_five
	    high_five = ForumHighFive.where(user_id: current_user.id, forum_id: params[:id])
	    if high_five.blank?
	      high_five = ForumHighFive.new(user_id: current_user.id, forum_id: params[:id])
	      if high_five.save
	      	forum = Forum.where(id: params[:id]).first
	      	forum.update_attribute(:high_five_count, forum.high_five_count + 1)
	      end
	      success_response("High Five Added", nil, forum, ForumSerializer)
	    else
	      failure_response("This post was liked already.")
	    end
	end

	def report_abuse
	    abuse = ForumAbuse.where(user_id: current_user.id, forum_id: params[:id])
	    if abuse.blank?
	      abuse = ForumAbuse.new(user_id: current_user.id, forum_id: params[:id])
	      if abuse.save
	      	forum = Forum.where(id: params[:id]).first
                if forum.abuse_count.blank?
	      	  forum.update_attribute(:abuse_count, 1)
                else
                  forum.update_attribute(:abuse_count, forum.abuse_count + 1)
                end
	      end
	      success_response("Abuse report sent", nil, forum, ForumSerializer)
	    else
	      failure_response("You have already reported abuse this Forum")
	    end
	end

	def destroy
		forum = Forum.where(id: params[:id]).first
		if forum.blank?
			failure_response("No records found.")
		else
			unless forum.from_user_id == current_user.id
				failure_response("You are not authorised to delete this post.")
			else
				if forum.completely_deleted
					user_forum_ids = UserForum.where("circle_id = ? AND user_id = ?", params[:circle_id], current_user.id).pluck(:forum_id)
					forums = Forum.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND circle_id = ? AND (shared_with = ? OR from_user_id = ? OR id in (?))", params[:circle_id], "all", current_user.id, user_forum_ids).page(params[:page]).per(params[:per_page])
					if forums.blank?
						failure_response("Post was deleted successfully. No more records found")
					else
						meta = { total_pages: forums.total_pages}
						success_array_response("Post was deleted successfully.", meta.as_json, forums, ForumSerializer)
					end
				else
					failure_response("We can't delete post at this moment.")
				end
			end
		end
		
	end
end
              
