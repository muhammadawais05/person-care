class ForumSerializer < ActiveModel::Serializer
attributes :id, :content, :location, :shared_with, :abuse_count,:like_count, :dislike_count, :comment_count, :topic, :current_user_report_abuse, :high_five_count, :created_at, :updated_at, :current_user_high_five, :current_user_dislike, :current_user_like, :created_at
  #:parent_id, :from_user_id, :circle_id,:is_abuse_action_taken, :abuse_action_taken_by, :abuse_action, :abuse_action_taken_at,

  has_one :threat_level
  has_one :user, :key => :from_user, serializer: FromUserSerializer
  has_many :users, through: :user_forums, :key=> :shared_with_users, serializer: FromUserSerializer
  has_many :comments,:class_name => "forum", :foreign_key => "parent_id", serializer: ForumCommentSerializer
  has_many :forumattachments

  def current_user_high_five
  	ForumHighFive.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def current_user_report_abuse
  	ForumAbuse.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def current_user_like
  	ForumLike.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def current_user_dislike
  	ForumDislike.where(user_id: current_user.id, forum_id: object.id).blank? ? false : true
  end

  def total_pages
    object.total_pages
  end

end
