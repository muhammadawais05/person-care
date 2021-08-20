class DashboardController < ApplicationController
  # before_action :check_admin_user,
  before_action :setup_calendar, only: [:index, :calendar]

  def index
    admin_ids = User.find_by_sql("select id from users where is_admin = true").map(&:id)
    member_cond = " is_admin = false"
    msg_cond = " ((shared_with = 'specific users' or shared_with = 'admin') or (walls.parent_id is not null and shared_with is null))"
    patient_cond = " parent_id is null"
    unless current_user.is_superadmin
      member_cond += " AND healthcoach_user_id = #{current_user.id} and healthcoach_indicator = 1"
      msg_cond += " AND users.healthcoach_indicator = 1 and walls.healthcoach_user_id = #{current_user.id}"
      @messages = Wall.find_by_sql("select walls.parent_id, walls.content, walls.id, walls.created_at, (select CASE WHEN users.screen_name is null THEN email ELSE screen_name END from users where users.id = walls.from_user_id) as user_name from walls inner join users on walls.from_user_id = users.id where #{msg_cond} order by walls.created_at desc")
      #@comments = Wall.find_by_sql("select walls.parent_id, walls.content, walls.created_at, (select CASE WHEN users.screen_name is null THEN email ELSE screen_name END from users where users.id = walls.from_user_id) as user_name from walls inner join users on walls.from_user_id = users.id where parent_id is not null AND users.healthcoach_indicator = 1 and walls.healthcoach_user_id = #{current_user.id}  order by created_at desc").group_by(&:parent_id)
      @patient_wall = patient_wall_data
    end
    meeting_users_cond = "healthcoach_user_id = #{current_user.id} AND is_admin = false"
    @members = User.get_users_with_pagination current_user, params[:page], meeting_users_cond, 0, false
    @abuse_messages = @abuse = Abuse.find_by_sql("select abuses.created_at, walls.content as content, walls.id as wall_id, (select CASE WHEN users.screen_name is null THEN email ELSE screen_name END as user_name from users where users.id = walls.from_user_id) as full_name from abuses inner join walls on abuses.wall_id = walls.id ")
    load_forums
    @current_user_id = current_user.id
  end

  def calendar
  end

  def refresh_wall
    @patient_wall = patient_wall_data
  end

  def refresh_forum
    load_forums
  end

  def refresh_inbox
    msg_cond = " ((shared_with = 'specific users' or shared_with = 'admin') or (walls.parent_id is not null and shared_with is null)) AND users.healthcoach_indicator = 1 and walls.healthcoach_user_id = #{current_user.id}"
    # msg_cond = " (shared_with = 'specific users' or shared_with = 'admin') or (walls.parent_id is not null and shared_with is null) AND users.healthcoach_indicator = 1 and walls.healthcoach_user_id = #{current_user.id}"
    @messages = Wall.find_by_sql("select walls.parent_id, walls.id, walls.from_user_id, walls.content, walls.id, walls.created_at, (select CASE WHEN users.screen_name is null THEN email ELSE screen_name END from users where users.id = walls.from_user_id) as user_name from walls inner join users on walls.from_user_id = users.id where #{msg_cond} order by walls.created_at desc")
  end

  private
    def load_forums
      forums = Forum.find_by_sql("select forums.id, CASE WHEN users.avatar_file_name is null THEN '/default_profile_pic.jpg' ELSE concat('/system/avatars/', users.id, '/small/', users.avatar_file_name) END as user_avatar, (CASE WHEN circle_roles.id is not null Then (CASE WHEN (select name from roles where roles.id = circle_roles.role_id) = 'Patient' THEN 'user-type-patient' ELSE 'user-type-supporter' END) ELSE '' END) as user_avatar_icon, CASE WHEN users.screen_name is null THEN email ELSE screen_name END as user_name, topic, content, forums.id as forum_id, comment_count, like_count, dislike_count, abuse_count, forums.created_at from forums left outer join users on forums.from_user_id = users.id left outer join user_circle_roles circle_roles on users.id = circle_roles.user_id")
      @patient_forums = forums.sort_by{|forum| forum.created_at}.reverse
      @patient_forums_commented = forums.sort_by { |forum| forum.comment_count }.reverse
      @patient_forums_favourite = forums.sort_by { |forum| forum.like_count }.reverse
    end

    def patient_wall_data
      patient_cond = "parent_id is null AND walls.from_user_id NOT IN (select id from users where is_admin = true) AND walls.healthcoach_indicator = 1 and walls.healthcoach_user_id = #{current_user.id}"
      Wall.find_by_sql("select walls.content, walls.from_user_id, walls.id, walls.created_at, threat_levels.description, CASE WHEN users.screen_name is null THEN users.email ELSE users.screen_name END as user_name, CASE WHEN users.avatar_file_name is null THEN '/default_profile_pic.jpg' ELSE concat('/system/avatars/', users.id, '/small/', users.avatar_file_name) END as user_avatar, (CASE WHEN circle_roles.id is not null Then (CASE WHEN (select name from roles where roles.id = circle_roles.role_id) = 'Patient' THEN 'user-type-patient' ELSE 'user-type-supporter' END) ELSE '' END) as user_avatar_icon from walls inner join users on walls.from_user_id = users.id and users.healthcoach_indicator = 1 left outer join threat_levels on walls.threat_level_id = threat_levels.id left outer join user_circle_roles circle_roles on users.id = circle_roles.user_id where #{patient_cond.to_s}  order by walls.created_at desc")
    end
end
