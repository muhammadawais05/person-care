require 'aws-sdk-s3'
class ForumsController < ApplicationController
  use_growlyflash
  #before_action :set_forum, only: [:show, :edit, :update, :destroy]
  #before_action :set_circle
  respond_to :js

  def index
    #@forums = Forum.get_posts(params[:circle_id], current_user.id)
     #@forums = Forum.where("parent_id is null AND from_user_id NOT IN (?)", User.where(is_admin: true).pluck(:id)).order('created_at DESC')
     @forums = Forum.where("parent_id is null").order('created_at DESC')
     @patient_forums_commented = Forum.where("parent_id is null").order('comment_count DESC')
     @patient_forums_favourite = Forum.where("parent_id is null").order('like_count DESC')
     @abuse = ForumAbuse.all.order("created_at DESC")
    #respond_with(@forums)
   #respond_to format.html
  end

 # def show
  #  @forums = Forum.where("parent_id is null").order('created_at DESC')
   # @comments = Forum.where(:parent_id => params[:id])
   # @like_count = ForumHighFive.where(forum_id: params[:id]).count
   # respond_with(@forums)
  #end

  def new
    @forums = Forum.new
    @user = User.where(id: params[:user_id]).first
    #@circle = @user.user_circle_roles.first.circle
    respond_to do |format|
      format.js
    end
  end

  def edit
  end

  def create
    @forums = Forums.new(forum_params)

    if params[:forum][:shared_with] == "specific users"
      if params[:user_ids].blank?
        message = "User ids can't be blank for shared with specific users"
      else
        user_ids = params[:user_ids].split(",").map(&:strip).map { |i| i.to_i }
        message = @forums.valid_user_forum_data(user_ids)
        if message.blank?
          user_ids.each do |userid|
           # @forums.user_forums << UserForum.new(circle_id: params[:forum][:circle_id], user_id: userid.to_i)
          end
        end
      end
    end

    if params[:forum][:content].blank?
      message = "Message can't be blank."
    end

    if message.blank?
      if @forums.save
        flash[:success] = "Post created successfully &nbsp;"
      else
        flash[:error] = "#{@forums.errors.full_messages.first.to_s} &nbsp;"
      end
    else
      flash[:alert] = message + " &nbsp;".html_safe
    end
    

    respond_to do |format|
      format.js
    end
  end

  def update
    @forums.update(forum_params)
    respond_with(@forums)
  end

  def abuses
     @forums = Forum.where("parent_id is null")
     #respond_to format.html
     
  end

  def abuse
  	@abuse = ForumAbuse.all.order("created_at DESC")
        #respond_with(@forums)
  end

  def abuse_action
    @forums = Forum.where(id: params[:forum_id]).first
    @forums.update_attributes(is_abuse_action_taken: true, abuse_action_taken_by: current_user.id, abuse_action: params[:abuse_action], abuse_action_taken_at: Time.now)
    ForumAbuse.where(forum_id: params[:forum_id]).delete_all
    respond_to do |format|
    	format.js
    end
     #respond_with(index)
  end

  def destroy
    @forums.destroy
    respond_with(@forums)
  end

  def addhighfive
    @already_liked = false
    @foums = Forum.all
   # @forums = Forum.all
    high_five = ForumLike.where(user_id: current_user.id, forum_id: params[:id])
    if high_five.blank?
      high_five = ForumLike.new(user_id: current_user.id, forum_id: params[:id])
      if high_five.save
         forums = Forum.where(id: params[:id]).first
        forums.update_attribute(:like_count, forums.like_count + 1)
      end
    else
      @already_liked = true
    end
    @like_count = ForumLike.where(forum_id: params[:id]).count
      if(@already_liked == true)
        @message = "Already You have liked"+ " &nbsp;"
        flash[:alert] = "Already You have liked" + " &nbsp;"
     else
         @message = "You have liked"+ " &nbsp;"
         flash[:success] = "You have liked" + " &nbsp;"
     end

      respond_with(index)
 end


def add_dislike
     
  @already_disliked = false
    @foums = Forum.all
   # @forums = Forum.all
    high_five = ForumDislike.where(user_id: current_user.id, forum_id: params[:id])
    if high_five.blank?
      high_five = ForumDislike.new(user_id: current_user.id, forum_id: params[:id])
      if high_five.save
         forums = Forum.where(id: params[:id]).first
        forums.update_attribute(:dislike_count, forums.dislike_count + 1)
      end
    else
      @already_disliked = true
    end
    @dislike_count = ForumDislike.where(forum_id: params[:id]).count
     if(@already_disliked == true)
        @message = "Already You have disliked"+ " &nbsp;"
        flash[:alert] = "Already You have disliked" + " &nbsp;"
     else
         @message = "You have disliked"+ " &nbsp;"
         flash[:success] = "You have disliked" + " &nbsp;"
     end
      respond_with(index)
end 



def add_abuse
     
    @already_abuse = false
    @foums = Forum.all
   abuse = ForumAbuse.where(user_id: current_user.id, forum_id: params[:id])
    if abuse.blank?
      abuse = ForumAbuse.new(user_id: current_user.id, forum_id: params[:id])
      if abuse.save
         forums = Forum.where(id: params[:id]).first
         forums.update_attribute(:abuse_count, forums.abuse_count + 1)
      end
    else
      @already_abuse = true
    end
    @abuse_count = ForumAbuse.where(forum_id: params[:id]).count
     if(@already_abuse == true)
        @message = "Already You have Abused"+ " &nbsp;"
        flash[:alert] = "Already You have Abused" + " &nbsp;"
     else
         @message = "You have Abused"+ " &nbsp;"
         flash[:success] = "You have Abused" + " &nbsp;"
     end
      respond_with(index)
end 


def addhighfive_comment
    @already_liked = false
    @foums = Forum.all
   # @forums = Forum.all
    high_five = ForumCommentLike.where(user_id: current_user.id, forum_id: params[:id])
    if high_five.blank?
      high_five = ForumCommentLike.new(user_id: current_user.id, forum_id: params[:id])
      if high_five.save
         forums = Forum.where(id: params[:id]).first
        forums.update_attribute(:like_count, forums.like_count + 1)
      end
    else
      @already_liked = true
    end
    @like_count = ForumCommentLike.where(forum_id: params[:id]).count
      if(@already_liked == true)
        @message = "Already You have liked"+ " &nbsp;"
        flash[:alert] = "Already You have liked this Comment" + " &nbsp;"
     else
         @message = "You have liked"+ " &nbsp;"
         flash[:success] = "You have liked this Comment" + " &nbsp;"
     end
     respond_with(index)
 end


def add_dislike_comment
  @already_disliked = false
    @foums = Forum.all
   # @forums = Forum.all
    high_five = ForumCommentDislike.where(user_id: current_user.id, forum_id: params[:id])
    if high_five.blank?
      high_five = ForumCommentDislike.new(user_id: current_user.id, forum_id: params[:id])
      if high_five.save
         forums = Forum.where(id: params[:id]).first
        forums.update_attribute(:dislike_count, forums.dislike_count + 1)
      end
    else
      @already_disliked = true
    end
    @dislike_count = ForumCommentDislike.where(forum_id: params[:id]).count
     if(@already_disliked == true)
        @message = "Already You have disliked"+ " &nbsp;"
        flash[:alert] = "Already You have disliked this comment" + " &nbsp;"
     else
         @message = "You have disliked"+ " &nbsp;"
         flash[:success] = "Already You have disliked this comment" + " &nbsp;"
     end
      respond_with(index)
end 


def add_abuse_comment
    @already_abuse = false
    @foums = Forum.all
   abuse = ForumCommentAbuse.where(user_id: current_user.id, forum_id: params[:id])
    if abuse.blank?
      abuse = ForumCommentAbuse.new(user_id: current_user.id, forum_id: params[:id])
      if abuse.save
         forums = Forum.where(id: params[:id]).first
         forums.update_attribute(:abuse_count, forums.abuse_count + 1)
      end
    else
      @already_abuse = true
    end
    @comment = Forum.where(id: params[:id]).first
    @abuse_count = ForumCommentAbuse.where(forum_id: params[:id]).count
     if(@already_abuse == true)
        @message = "Already You have Abused"+ " &nbsp;"
        flash[:alert] = "Already You have Abused this comment" + " &nbsp;"
     else
         @message = "You have Abused"+ " &nbsp;"
         flash[:success] = "You have Abused this comment" + " &nbsp;"
     end
      #respond_with(index)
end 



 def createforum
     if params[:forum][:topic].blank?

        flash[:alert] = "Please Enter Topic" + " &nbsp;" 

     elsif params[:forum][:content].blank?

        flash[:alert] = "Please Enter description" + " &nbsp;" 

    else
           upload = params[:upload]
           puts upload
      unless upload.blank?
          unless upload['datafile'].blank? 
             puts upload['datafile'].content_type
               if( upload['datafile'].content_type != 'image/jpg' or  upload['datafile'].content_type !='image/jpeg'  or  upload['datafile'].content_type != 'image/png' or  upload['datafile'].content_type != 'image/gif')
               flash[:alert] = "Please select correct Image Format" + " &nbsp;" 
               end
          end

         unless upload['audiofile'].blank? 
               if( upload['audiofile'].content_type != 'image/jpg' or  upload['audiofile'].content_type == 'image/jpeg'  or  upload['audiofile'].content_type = 'image/png' or  upload['audiofile'].content_type = 'image/gif')
               flash[:alert] = "Please select correct Audio Format" + " &nbsp;" 
               end
          end

         unless upload['videofile'].blank? 
               if( upload['videofile'].content_type =='image/jpg' or  upload['videofile'].content_type == 'image/jpeg'  or  upload['videofile'].content_type == 'image/png' or  upload['videofile'].content_type == 'image/gif')
               flash[:alert] = "Please select correct Video Format" + " &nbsp;" 
               end
          end
        end

          @forum_insert = Forum.new( from_user_id: current_user.id, 
						circle_id: 0,
                                                topic: params[:forum][:topic],  
						content: params[:forum][:content],
						shared_with: 'all',
						#parent_id: 0,
						location: '',
          					healthcoach_user_id: current_user.healthcoach_user_id,
                                                healthcoach_indicator: current_user.healthcoach_indicator)
           @forums  = Forum.where(id: @forum_insert.id).first
		        d =Time.now()
			date = d.strftime("%Y%m%d")   
			time = d.strftime("%H%M%S")  
                        date_time = date+'_'+time+'_'
                        if @forum_insert.save
                             unless upload.blank?
				 unless upload['datafile'].blank?
                                   directory = 'https://dnxarei1wqhdd.cloudfront.net/'+upload['datafile'].original_filename
				  @post = Forumattachment.save(params[:upload])
				 file_names= 'https://dnxarei1wqhdd.cloudfront.net/'+date+'_'+time+'_'+upload['datafile'].original_filename
				 @forum_insert.forumattachments.create(:forum_id => @forum_insert.id, :forums_file_name  => upload['datafile'].original_filename, :forums_content_type => upload['datafile'].content_type , :forums_file_size => upload['datafile'].size, :forums_url_original => file_names, :forums_updated_at => @forum_insert.created_at, :sha_key => '12DyWX2HGSRwCLr2PL1zy3vJ/6KDcUMlFXyyyoHai8I=')
				 end
				 unless upload['audiofile'].blank?
                                   directory = 'https://dnxarei1wqhdd.cloudfront.net/'+upload['audiofile'].original_filename
				  @post = Forumattachment.save_audio(params[:upload])
				 file_names= 'https://dnxarei1wqhdd.cloudfront.net/'+date+'_'+time+'_'+upload['audiofile'].original_filename
				 @forum_insert.forumattachments.create(:forum_id => @forum_insert.id, :forums_file_name  => upload['audiofile'].original_filename, :forums_content_type => upload['audiofile'].content_type , :forums_file_size => upload['audiofile'].size, :forums_url_original => file_names, :forums_updated_at => @forum_insert.created_at, :sha_key => '12DyWX2HGSRwCLr2PL1zy3vJ/6KDcUMlFXyyyoHai8I=')
				 end

				unless upload['videofile'].blank?
                                   directory = 'https://dnxarei1wqhdd.cloudfront.net/'+upload['videofile'].original_filename
				  @post = Forumattachment.save_video(params[:upload])
				 file_names= 'https://dnxarei1wqhdd.cloudfront.net/'+date+'_'+time+'_'+upload['videofile'].original_filename
				 @forum_insert.forumattachments.create(:forum_id => @forum_insert.id, :forums_file_name  => upload['videofile'].original_filename, :forums_content_type => upload['videofile'].content_type , :forums_file_size => upload['videofile'].size, :forums_url_original => file_names, :forums_updated_at => @forum_insert.created_at, :sha_key => '12DyWX2HGSRwCLr2PL1zy3vJ/6KDcUMlFXyyyoHai8I=')
				end
                                @message = "Forum posted successfully"+ " &nbsp;"
                               flash[:success] = "Forum posted successfully" + " &nbsp;"
                             end
                         end
                @message = "Forum posted successfully"+ " &nbsp;"
		#flash[:success] = "Forum posted successfully" + " &nbsp;"
     end

        # @message =  @forum_insert.errors.full_messages.join(", ") + " &nbsp;"
        # flash[:alert] =  @forum_insert.errors.full_messages.first.to_s + " &nbsp;"
        
 end

			

  def comments
    if params[:forum][:content].blank?
      flash[:alert] = "Comment can't be left blank. &nbsp;".html_safe
    else  
      #puts params[:forum][:content]
      #puts params[:id]
      #puts current_user.id
      #healthcoach_user_id= 0
      #healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id
      @comment = Forum.new(content: params[:forum][:content],circle_id: 0, parent_id: params[:id], from_user_id: current_user.id,healthcoach_user_id: current_user.healthcoach_user_id,healthcoach_indicator: current_user.healthcoach_indicator)
      unless params[:id].blank?
            forums = Forum.where(id: params[:id]).first
            forums.update_attribute(:comment_count, forums.comment_count + 1)
            @user = User.where(:id => forums.from_user_id).first
                                 unless @user.blank?
                                  SendNotification.emailnotification_forum(@user.email,current_user.screen_name,forums.topic )
                              end
      end

      if @comment.save
        @message = "Comment posted successfully"+ " &nbsp;"
        flash[:success] = "Comment posted successfully" + " &nbsp;"
      else
        @message = @comment.errors.full_messages.join(", ") + " &nbsp;"
        flash[:alert] = @comment.errors.full_messages.first.to_s + " &nbsp;"
      end
    end
    
  end
  private
    def set_forum
      @Forums = Forums.find(params[:id])
    end

    #def set_circle
     # @circle = Circle.where(id: params[:circle_id]).first
   # end

    def forums_params
      #params.require(:forums).permit(:parent_id, :from_user_id, :circle_id, :content, :location, :shared_with, :threat_id)
      params.require(:forums).permit(:parent_id, :from_user_id,:content, :location, :shared_with, :threat_id)
    end
end
