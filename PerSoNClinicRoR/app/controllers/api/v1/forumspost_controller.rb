class Api::V1::ForumspostController < Api::V1::BaseController

	def old_show 
                orderby = nil
                orderby= params[:like_count]              
                checkcount= params[:limitcount] 
                forums = Forum.where('abuse_action != ? OR abuse_action is null', "Approved").where("#{checkcount} AND parent_id is null AND (shared_with = ?)", "all").order(orderby)
                if forums.blank?
			failure_response("No records found")
		else
			#meta = { total_pages: forums.total_pages}
			success_array_response("Records found",nil, forums, ForumSerializer)
		end
           
	end

   def show
                 orderby = nil
                 orderby= params[:like_count]

                 if(params[:like_count] == 'like_count')
                     forums = Forum.where('abuse_action != ? OR abuse_action is null', "Approved").where(" like_count > 0 AND parent_id is null AND (shared_with = ?) ", "all").order("like_count DESC")
                   else
                      forums = Forum.where('abuse_action != ? OR abuse_action is null', "Approved").where("comment_count  > 0 AND parent_id is null AND (shared_with = ?) ", "all").order("comment_count DESC")
                   end

        if forums.blank?
            failure_response("No records found")
        else
           # meta = { total_pages: forums.total_pages}
            success_array_response("Records found", nil, forums, ForumSerializer)
        end
           
    end

    
    def forumtopics              
                   
        forum =   Forum.all.where('topic is not null' ).order("topic ASC")              
        if forum.blank?            
             render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        else            
              data =  forum.as_json(only:[:topic])
               render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
        end
    end

 end
