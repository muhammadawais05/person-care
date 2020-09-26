class ForumCommentSerializer < ActiveModel::Serializer
  attributes :id, :content, :location, :abuse_count, :like_count, :dislike_count, :current_user_report_abuse, :high_five_count, :created_at, :updated_at, :current_user_high_five, :current_user_dislike, :current_user_like
  #:parent_id, :from_user_id, :circle_id,:is_abuse_action_taken, :abuse_action_taken_by, :abuse_action, :abuse_action_taken_at,

  has_one :user, :key => :from_user, serializer: FromUserSerializer

  def current_user_high_five
  	ForumHighFive.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def current_user_report_abuse
  	ForumCommentAbuse.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def current_user_like
  	ForumCommentLike.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def current_user_dislike
  	ForumCommentDislike.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

end
