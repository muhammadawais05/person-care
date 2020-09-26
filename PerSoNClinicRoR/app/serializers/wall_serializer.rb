class WallSerializer < ActiveModel::Serializer
  attributes :id, :content, :location, :shared_with, :abuse_count, :current_user_report_abuse, :high_five_count, :created_at, :updated_at, :current_user_high_five
  #:parent_id, :from_user_id, :circle_id,:is_abuse_action_taken, :abuse_action_taken_by, :abuse_action, :abuse_action_taken_at,

  has_one :threat_level
  has_one :user, :key => :from_user, serializer: FromUserSerializer
  has_many :users, through: :user_walls, :key=> :shared_with_users, serializer: FromUserSerializer
  has_many :comments,:class_name => "Wall", :foreign_key => "parent_id", serializer: CommentSerializer
  has_many :wallattachments

  def current_user_high_five
  	HighFive.where(user_id: current_user.id, wall_id: object.id).blank? ? false : true
  end

  def current_user_report_abuse
  	Abuse.where(user_id: current_user.id, wall_id: object.id).blank? ? false : true
  end

  def total_pages
    object.total_pages
  end

end
