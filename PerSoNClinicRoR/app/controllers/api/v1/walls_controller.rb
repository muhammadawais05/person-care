class Api::V1::WallsController < Api::V1::BaseController
	before_filter lambda{ can_manage_circle(params[:circle_id]) }

	def index
		user_wall_ids = UserWall.where("circle_id = ? AND user_id = ?", params[:circle_id], current_user.id).pluck(:wall_id)
		#walls = Wall.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND circle_id = ? AND (shared_with = ? OR from_user_id = ? OR id in (?))", params[:circle_id], "all", current_user.id, user_wall_ids).page(params[:page]).per(params[:per_page])
walls = Wall.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND circle_id = ? AND (shared_with = ? OR from_user_id = ? OR id in (?))", params[:circle_id], "all", current_user.id, user_wall_ids).paginate(page: params[:page], per_page: params[:per_page])
		if walls.blank?
			failure_response("The Wall is a private and secure space that you can use to communicate with your support group and share your progress. Go to the Support member invitation screen (add support member icon here) and invite your friends and loved ones to support you through your journey.")
		else
			meta = { total_pages: walls.total_pages}
			success_array_response("Records found", meta.as_json, walls, WallSerializer)
		end
	end

	def check_sha
	  unless params[:sha_key].blank?
	    wall_attachment = Wallattachment.find_by(:sha_key => params[:sha_key])
	    unless wall_attachment.nil?
	      success_response("SHA key found", nil, wall_attachment, WallattachmentSerializer)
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
                         
                           wall = Wall.new( from_user_id: current_user.id, 
						circle_id: params[:circle_id],
						content: params[:content],
						shared_with: params[:shared_with],
						parent_id: params[:parent_id],
						location: params[:location],
          					healthcoach_user_id: healthcoach_user_id,
                                                healthcoach_indicator: params[:healthcoach_indicator],
						threat_level_id: threat_level_id)
			if params[:shared_with] == "specific users"
				if params[:user_ids].blank?
					message = "User ids can't be blank for shared with specific users"
				else
					user_ids = params[:user_ids].split(",").map(&:strip).map { |i| i.to_i }
					message = wall.valid_user_wall_data(user_ids)
					if message.blank?
						user_ids.each do |userid|
							wall.user_walls << UserWall.new(circle_id: params[:circle_id], user_id: userid.to_i)
						end
					end
				end
			end
		end

		if params[:content].blank?
			message = "Content can't be blank" if params[:wall_attachments].blank?
		end

		if message.blank?

			if wall.save 
				 unless params[:wallupload_url_original].blank?
				   wall.wallattachments.create(:wall_id => wall.id, :wallupload_file_name  => params[:wallupload_file_name], :wallupload_content_type => params[:wallupload_content_type], :wallupload_file_size => params[:wallupload_file_size], :wallupload_url_original => params[:wallupload_url_original], :wallupload_updated_at => wall.created_at, :sha_key => params[:sha_key])
				 end
				if wall.parent_id.blank?
					message = "Wall created successfully"
					success_response(message, nil, wall, WallSerializer)
				else
                                        walls_rec = Wall.where(id: params[:parent_id]).first                              
                                       @user = User.where(:id => walls_rec.from_user_id).first
                                       unless @user.blank?
                                           SendNotification.emailnotification_wall(@user.email,current_user.screen_name)
                                       end
					message = "Comment created successfully"
					success_response(message, nil, wall, CommentSerializer)
				end
			else
				failure_response(wall.errors.full_messages.join(", "))
			end
		else
			failure_response(message)
		end
	end

	def show
		wall = Wall.where(id: params[:id]).first
		if wall.blank?
			failure_response("No records found")
		else
			unless params[:media_viewed].blank?
			  MediaView.create(:user_id => current_user.id, :wall_id => wall.id)
			end
			success_response("Records found", nil, wall, WallSerializer)
		end
	end

	def high_five
	    high_five = HighFive.where(user_id: current_user.id, wall_id: params[:id])
	    if high_five.blank?
	      high_five = HighFive.new(user_id: current_user.id, wall_id: params[:id])
	      if high_five.save
	      	wall = Wall.where(id: params[:id]).first
	      	wall.update_attribute(:high_five_count, wall.high_five_count + 1)
	      end
	      success_response("High Five Added", nil, wall, WallSerializer)
	    else
	      failure_response("This post was liked already.")
	    end
	end

	def report_abuse
	    abuse = Abuse.where(user_id: current_user.id, wall_id: params[:id])
	    if abuse.blank?
	      abuse = Abuse.new(user_id: current_user.id, wall_id: params[:id])
	      if abuse.save
	      	wall = Wall.where(id: params[:id]).first
	      	wall.update_attribute(:abuse_count, wall.abuse_count + 1)
	      end
	      success_response("Abuse report sent", nil, wall, WallSerializer)
	    else
	      failure_response("You have already reported abuse this wall")
	    end
	end

	def destroy
		wall = Wall.where(id: params[:id]).first
		if wall.blank?
			failure_response("No records found.")
		else
			unless wall.from_user_id == current_user.id
				failure_response("You are not authorised to delete this post.")
			else
				if wall.completely_deleted
					user_wall_ids = UserWall.where("circle_id = ? AND user_id = ?", params[:circle_id], current_user.id).pluck(:wall_id)
					walls = Wall.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND circle_id = ? AND (shared_with = ? OR from_user_id = ? OR id in (?))", params[:circle_id], "all", current_user.id, user_wall_ids).page(params[:page]).per(params[:per_page])
					if walls.blank?
						failure_response("Post was deleted successfully. No more records found")
					else
						meta = { total_pages: walls.total_pages}
						success_array_response("Post was deleted successfully.", meta.as_json, walls, WallSerializer)
					end
				else
					failure_response("We can't delete post at this moment.")
				end
			end
		end
		
	end
end
