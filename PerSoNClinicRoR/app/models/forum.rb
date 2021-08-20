class Forum < ActiveRecord::Base

  has_many :user_forums, :dependent => :destroy
  has_many :users, through: :user_forums
  has_many :forum_high_fives, :class_name => "ForumHighFive", :foreign_key => "forum_id", :dependent => :destroy
  belongs_to :user, :class_name => "User", :foreign_key => "from_user_id"
  has_many :forum_abuses, :class_name => "ForumAbuse", :foreign_key => "user_id", :dependent => :destroy
  belongs_to :threat_level
  has_many :comments, :class_name => "Forum", :foreign_key => "parent_id", :dependent => :destroy
  has_many :forumattachments, :dependent => :destroy
  has_many :forum_media_views, :dependent => :destroy # need to chane this
  has_many :forum_likes, :class_name => "ForumLike", :foreign_key => "forum_id", :dependent => :destroy
  has_many :forum_dislikes, :class_name => "ForumDislike", :foreign_key => "forum_id", :dependent => :destroy

  after_create :generate_event
  #default_scope { order('created_at DESC') }

  # validates :content, presence: true
  validates :from_user_id, presence: true
  validates :circle_id, presence: true
  validate :shared_with_method

  scope :person_community, ->(where_condition="") { find_by_sql("select forums.id, CASE WHEN users.avatar_file_name is null THEN '/default_profile_pic.jpg' ELSE concat('/system/avatars/', users.id, '/small/', users.avatar_file_name) END as user_avatar, (CASE WHEN circle_roles.id is not null Then (CASE WHEN (select name from roles where roles.id = circle_roles.role_id) = 'Patient' THEN 'user-type-patient' ELSE 'user-type-supporter' END) ELSE '' END) as user_avatar_icon, CASE WHEN users.screen_name is null THEN email ELSE screen_name END as user_name, topic, content, forums.id as forum_id, comment_count, like_count, dislike_count, abuse_count, forums.created_at from forums left outer join users on forums.from_user_id = users.id left outer join user_circle_roles circle_roles on users.id = circle_roles.user_id #{where_condition}") }

  def shared_with_method
    if self.parent_id.blank? && self.shared_with.blank?
      errors.add(:base, "shared with can't be blank")
    end
  end


  def self.get_posts(circle_id, user_id)
    user = User.where(id: user_id).first
    if user.is_admin?
      posts = Forum.where("parent_id is null AND circle_id = ?", circle_id)
    else
      posts = []
      posts << Forum.where("parent_id is null AND circle_id = ? AND shared_with = ?", circle_id, "all")
      posts << Forum.where("parent_id is null AND circle_id = ? AND from_user_id = ?", circle_id, user_id)
      posts << Forum.where(:id => UserForum.where("circle_id = ? AND user_id = ?", circle_id, user_id).pluck(:forum_id), :parent_id => nil)
    end
    posts.flatten.uniq
  end

  def valid_user_forum_data(user_ids)
    message =""
    valid_ids = UserCircleRole.where(circle_id: self.circle_id, user_id: user_ids).pluck(:user_id)
    rest_ids = user_ids - valid_ids
    admin_ids = User.where(id: rest_ids, is_admin: true).pluck(:id)
    bad_ids = rest_ids - admin_ids
    unless bad_ids.blank?
      message = "#{bad_ids.join(", ")} are invalid user ids"
    end
  end

  def comments
    Forum.where(:parent_id => self.id).order("id DESC")
  end

  def high_five
    ForumHighFive.where(forum_id: self.id).count
  end

  def like
    ForumLike.where(forum_id: self.id).count
  end

  def dislike
    ForumDislike.where(forum_id: self.id).count
  end

  def threat_class
    self.threat_level.description.downcase.gsub(" ", "_") unless self.threat_level.blank?
  end

  def completely_deleted
    UserForum.where(forum_id: self.id).delete_all
    ForumHighFive.where(forum_id: self.id).delete_all
    ForumLike.where(forum_id: self.id).delete_all
    ForumDislike.where(forum_id: self.id).delete_all
    ForumAbuse.where(forum_id: self.id).delete_all
                Forumattachment.where(forum_id: self.id).delete_all
    Forum.where(parent_id: self.id).delete_all
    self.destroy
  end

  def threat_level_value
    if self.threat_level_id == 1
      3
    elsif self.threat_level_id == 3
      1
    else
      self.threat_level_id
    end
  end

  private
    def generate_event
      EventNotificationService.notify("forum_update", Time.now)
    end
end
