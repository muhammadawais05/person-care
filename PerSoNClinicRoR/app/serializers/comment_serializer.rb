class CommentSerializer < ActiveModel::Serializer
  attributes :id, :content, :location, :abuse_count, :current_user_report_abuse, :high_five_count, :created_at, :updated_at, :current_user_high_five
  #:parent_id, :from_user_id, :circle_id,:is_abuse_action_taken, :abuse_action_taken_by, :abuse_action, :abuse_action_taken_at,

  has_one :user, :key => :from_user, serializer: FromUserSerializer

  def current_user_high_five
  	HighFive.where(user_id: current_user.id, wall_id: object.id).blank? ? false : true
  end

  def current_user_report_abuse
  	Abuse.where(user_id: current_user.id, wall_id: object.id).blank? ? false : true
  end
end
