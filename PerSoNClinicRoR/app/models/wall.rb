class Wall < ActiveRecord::Base
  has_many :user_walls, :dependent => :destroy
  has_many :users, through: :user_walls
  has_many :high_fives, :class_name => "HighFive", :foreign_key => "wall_id", :dependent => :destroy
  belongs_to :user, :class_name => "User", :foreign_key => "from_user_id"
  has_many :abuses, :class_name => "Abuse", :foreign_key => "user_id", :dependent => :destroy
  belongs_to :threat_level
  has_many :comments, :class_name => "Wall", :foreign_key => "parent_id", :dependent => :destroy
  has_many :wallattachments, :dependent => :destroy
  has_many :media_views, :dependent => :destroy

  default_scope { order('created_at DESC') }

  # validates :content, presence: true
  validates :from_user_id, presence: true
  validates :circle_id, presence: true
  validate :shared_with_method

  after_create :generate_event

  def shared_with_method
    if self.parent_id.blank? && self.shared_with.blank?
      errors.add(:base, "shared with can't be blank")
    end
  end

  def self.get_posts(circle_id, user_id)
    user = User.where(id: user_id).first
    if user.is_admin?
      posts = Wall.where("parent_id is null AND circle_id = ?", circle_id)
    else
      posts = []
      posts << Wall.where("parent_id is null AND circle_id = ? AND shared_with = ?", circle_id, "all")
      posts << Wall.where("parent_id is null AND circle_id = ? AND from_user_id = ?", circle_id, user_id)
      posts << Wall.where(:id => UserWall.where("circle_id = ? AND user_id = ?", circle_id, user_id).pluck(:wall_id), :parent_id => nil)
    end
    [posts].flatten.uniq
  end

  def valid_user_wall_data(user_ids)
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
    Wall.where(:parent_id => self.id)
  end

  def high_five
    HighFive.where(wall_id: self.id).count
  end

  def threat_class
    self.threat_level.description.downcase.gsub(" ", "_") unless self.threat_level.blank?
  end

  def completely_deleted
    UserWall.where(wall_id: self.id).delete_all
    HighFive.where(wall_id: self.id).delete_all
    Abuse.where(wall_id: self.id).delete_all
    Wallattachment.where(wall_id: self.id).delete_all
    Wall.where(parent_id: self.id).delete_all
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
    if user.is_admin
      EventNotificationService.notify("wall_update/#{user.notification_token}", Time.now)

    elsif user.healthcoach_user.present?
      EventNotificationService.notify("wall_update/#{user.healthcoach_user.notification_token}", Time.now)
    end
  end
end
