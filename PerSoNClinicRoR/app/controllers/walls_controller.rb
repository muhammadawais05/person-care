class WallsController < ApplicationController
  use_growlyflash
  before_action :set_wall, only: [:show, :edit, :update, :destroy]
  before_action :set_circle
  respond_to :js

  def index
    @walls = Wall.get_posts(params[:circle_id], current_user.id)
    respond_with(@walls)
    @auditinsert = audit_user('walls_info', session[:user_id],'monitor')
  end

   def audit_user(location,userid,actions)
              if (session[:user_id] != nil) then
                         start_time = Time.parse(cookies[:start_time])
                         total_seconds = Time.now - start_time
                         minutes = (total_seconds % 3600 ).to_i
		         @audit_insert = Audit.new( user_id: session[:user_id],module_name:  cookies[:module_name], start_time:  cookies[:start_time],end_time: Time.now,location:  cookies[:location],created_at: Time.now,updated_at: Time.now,parent_start_time: Time.now,healthcoach_user_id: current_user.id,spent_minutes: minutes,actions: actions)
		         @audit_insert.save() 
                         cookies[:start_time] = Time.now
			 session[:user_id] = userid
                         cookies[:location] = location
                 else
			 cookies[:start_time] = Time.now
			 session[:user_id] = userid
                         cookies[:location] = location
                 end
               return 'success'
   end

  def show
    @comments = Wall.where(:parent_id => @wall.id)
    @like_count = HighFive.where(wall_id: params[:id]).count
    respond_with(@wall)
  end

  def new
    @wall = Wall.new
    @user = User.where(id: params[:user_id]).first
    @circle = @user.user_circle_roles.first.circle
    respond_to do |format|
      format.js
    end
  end

  def edit
  end

  def create
    @wall = Wall.new(wall_params)
    @wall.healthcoach_indicator = 1
    @wall.healthcoach_user_id = current_user.id
    if params[:wall][:shared_with] == "specific users"
      if params[:user_ids].blank?
        message = "User ids can't be blank for shared with specific users"
      else
        user_ids = params[:user_ids].split(",").map(&:strip).map { |i| i.to_i }
        message = @wall.valid_user_wall_data(user_ids)
        if message.blank?
          user_ids.each do |userid|
            @wall.user_walls << UserWall.new(circle_id: params[:wall][:circle_id], user_id: userid.to_i)
          end
        end
      end
    end

    if params[:wall][:content].blank?
      message = "Message can't be blank."
    end

    if message.blank?
      if @wall.save
         flash[:success] = "Post created successfully &nbsp;"
      else
        flash[:error] = "#{@wall.errors.full_messages.first.to_s} &nbsp;"
      end
    else
      flash[:alert] = message + " &nbsp;".html_safe
    end
    

    respond_to do |format|
      format.js
    end
  end

  def update
    @wall.update(wall_params)
    respond_with(@wall)
  end

  def destroy
    @wall.destroy
    respond_with(@wall)
  end

  def add_high_five
    @already_liked = false
    high_five = HighFive.where(user_id: current_user.id, wall_id: params[:id])
    if high_five.blank?
      high_five = HighFive.new(user_id: current_user.id, wall_id: params[:id])
      if high_five.save
        wall = Wall.where(id: params[:id]).first
        wall.update_attribute(:high_five_count, wall.high_five_count + 1)
      end
    else
      @already_liked = true
    end
    @like_count = HighFive.where(wall_id: params[:id]).count

  end

  def comments
    if params[:wall][:content].blank?
      flash[:alert] = "Comment can't be left blank. &nbsp;".html_safe
    else
      @comment = Wall.new(content: params[:wall][:content], parent_id: params[:id], circle_id: params[:circle_id], from_user_id: current_user.id)
      if @comment.save
        @auditinsert = audit_user('walls_info', session[:user_id],'create_wall')
        @message = "Comment posted successfully"+ " &nbsp;"
        flash[:success] = "Comment posted successfully" + " &nbsp;"
      else
        @message = @comment.errors.full_messages.join(", ") + " &nbsp;"
        flash[:alert] = @comment.errors.full_messages.first.to_s + " &nbsp;"
      end
    end
    
  end
  private
    def set_wall
      @wall = Wall.find(params[:id])
    end

    def set_circle
      @circle = Circle.where(id: params[:circle_id]).first
    end

    def wall_params
      params.require(:wall).permit(:parent_id, :from_user_id, :circle_id, :content, :location, :shared_with, :threat_id)
    end
end
