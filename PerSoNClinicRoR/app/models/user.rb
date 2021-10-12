class User < ActiveRecord::Base
  devise :invitable, :database_authenticatable, :registerable,
    :recoverable, :rememberable, :trackable, :validatable, :invitable, :async

  PER_PAGE = 10
  AGE_GROUP = ["--select anyone age group--","10-20","21-30","31-40", "41-50", "51-60", "61-70"]
  GENDER = ["--select  gender--","Male", "Female"]
  PREFERRED = ["Email", "Phone"]
  HEALTHCOACH_TYPE = ["--select your service--","Smoking Addiction", "Chronic Condition","Depression"]

  after_create :create_membership_histroy
  before_update :update_membership_history
  before_save :set_account_status, :save_old_screen_name
  before_destroy :destroy_supporters, :destroy_activites

  belongs_to :account_status
  has_many :scheduled_meetings, foreign_key: :scheduler_id, class_name: "Meeting", dependent: :destroy
  has_many :user_circle_roles
  has_many :audits
  has_many :user_walls, :dependent => :destroy

  has_many :circles, :through => :user_circle_roles, :foreign_key => "owner_id", :dependent => :destroy
  has_many :roles, :through => :user_circle_roles
  has_many :high_fives, :class_name => "HighFive", :foreign_key => "user_id", :dependent => :destroy
  has_many :abuses, :class_name => "Abuse", :foreign_key => "user_id", :dependent => :destroy
  has_one :user_drug_pack, :dependent => :destroy
  has_one :goal_setting, :dependent => :destroy
  has_many :journals, :dependent => :destroy
  has_many :user_drug_datas, :dependent => :destroy
  has_one :user_drug_cost, :dependent => :destroy
  has_many :user_device_datas, :dependent => :destroy
  has_many :activity_details, :dependent => :destroy
  has_many :membership_histories

  has_one :subscription, dependent: :destroy
  belongs_to :counsellor_type

  has_many :edit_entries, :dependent => :destroy
  has_many :journal_reports, :dependent => :destroy
  has_many :library_reports, :dependent => :destroy
  has_many :sms_entries, :dependent => :destroy
  has_many :user_activities, :dependent => :destroy
  has_many :widget_entries, :dependent => :destroy
  has_many :walls, :foreign_key => "from_user_id", :dependent => :destroy
  has_many :notifications, :dependent => :destroy
  has_many :media_views, :dependent => :destroy
  has_many :forums, :foreign_key => "from_user_id", :dependent => :destroy
  has_many :user_healthcoaches, :foreign_key => "user_id", :dependent => :destroy

  belongs_to :healthcoach_user, foreign_key: "healthcoach_user_id", class_name: "User"

  accepts_nested_attributes_for :user_circle_roles, allow_destroy: true

  has_attached_file :avatar, :styles => { :thumb => "50X50", :small => "200x200>" },
    :url => "/system/:attachment/:id/:style/:filename",
    :path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension",
    :default_url => "/default_profile_pic.jpg"
  has_attached_file :background_image,
    :url => "/system/:attachment/:id/:style/:filename",
    :path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension",
    :default_url => "/missing.png"

  validates_attachment_content_type :avatar, :content_type => ["image/jpg", "image/jpeg", "image/png", "image/gif"]
  validates_attachment_content_type :background_image, :content_type => ["image/jpg", "image/jpeg", "image/png", "image/gif"]

  validates_confirmation_of :password

  def create_membership_histroy
    if healthcoach_user_id.present? && healthcoach_user_id != 0
      membership_histories.create(user_healthcoach_id: healthcoach_user_id, start_date: Date.today, amount: subscription.amount)
    end
  end

  def update_membership_history
    return unless healthcoach_user_id_changed?
    subscription.reload if subscription.present?
    prevous_history = membership_histories.find_by(user_healthcoach_id: healthcoach_user_id_was)
    prevous_history.update(end_date: Date.today) if prevous_history.present?
    membership_histories.create(user_healthcoach_id: healthcoach_user_id, start_date: Date.today, amount: subscription&.amount)
  end

  def meetings
    Meeting.joins(:meeting_attendees)
    .where("scheduler_id = :userId OR meeting_attendees.user_id = :userId", userId: self.id)
    .order(start_time: :asc)
  end

  def get_notification_token
    if is_admin
      notification_token
    else
      healthcoach_user&.notification_token
    end
  end

  def send_subscription_mail params
    if self.saved_changes.include?("healthcoach_user_id") && self.saved_changes.include?("healthcoach_indicator")
      type = params[:type]
      healthcoach = User.find(params[:healthcoach_user_id])
      MailNotifier.send_subscribe_mail(self, healthcoach, type).deliver
    end
  end

  def user_avatar_url
    if avatar_file_name.present?
      "/system/avatars/#{id}/small/#{avatar_file_name}"
    else
      '/default_profile_pic.jpg'
    end
  end

  def name
    self.screen_name.blank? ? self.email : self.screen_name
  end

  def full_name
    #self.first_name.blank? ? (self.screen_name.blank? ? self.email : self.screen_name) : "#{self.first_name} #{self.last_name}"
    self.screen_name.blank? ? self.email : self.screen_name
  end

  def is_admin?
    self.is_admin
  end

  def invited_by_user
    User.where(:id => self.invited_by_id).first
  end

  def is_active?
    self.account_status_id == AccountStatus.active_id ? true : false
  end

  def is_deactive?
    self.account_status_id == AccountStatus.deactive_id ? true : false
  end

  def is_deleted?
    self.account_status_id == AccountStatus.deleted_id ? true : false
  end

  def avatar_url_small
    self.avatar.url(:small)
  end

  def avatar_url_thumb
    self.avatar.url(:thumb)
  end

  def avatar_url_original
    self.avatar.url
  end

  def background_image_url
    self.background_image.url
  end

  def create_circle
    role = Role.where(name: "Patient").first
    circle = Circle.new(owner_id: self.id)
    circle.user_circle_roles.build(user_id: self.id, role_id: role.id)
    circle.save
  end

  def set_account_status
    self.account_status_id = AccountStatus.deactive_id if self.account_status_id.blank?
  end

  def avatar_image
    "default_profile_pic.jpg"

  end

  def has_goal_settings
    self.goal_setting.blank? ? false : true
  end

  def has_support_members
    #UserCircleRole.where("circle_id = ? AND user_id != ?", self.user_circle_roles.first.circle_id, self.id).blank? ? false : true
    UserCircleRole.where("circle_id = ? AND user_id != ?", UserCircleRole.first.circle_id, self.id).blank? ? false : true
  end

  def avatar_icon
    unless self.user_circle_roles.blank?
      if self.user_circle_roles.first.role_name == "Patient"
        "user-type-patient"
      else
        "user-type-supporter"
      end
    end
  end

  def avatar_icon_big
    unless self.user_circle_roles.blank?
      if self.user_circle_roles.first.role_name == "Patient"
        "user-type-patient-big"
      else
        "user-type-supporter-big"
      end
    end
  end

  def deliver_account_status_details
    MailNotifier.send_account_status_details(self).deliver
  end
  handle_asynchronously :deliver_account_status_details


  def send_heathcoach_notification(email,id)
    MailNotifier.send_heathcoach_notification_to_user(email,id).deliver
  end
  handle_asynchronously :send_heathcoach_notification


  def account_status_email
    self.is_active? ? "Activated" : "Deactivated"
  end

  def get_user_notification
    goal_setting = self.goal_setting
    unless goal_setting.blank?
      start_date = goal_setting.goal_start_date
      end_date = goal_setting.goal_end_date
      if start_date.to_date > Date.today
        msg = "Your PerSoN goals are going to start in #{(start_date.to_date - Date.today).to_i} day(s)"
      elsif start_date.to_date == Date.today
        msg = "Your goals are starting today. Your goal is to smoke no more than #{UserDrugData.totay_target(goal_setting)} cigarette(s) today. Good luck!"
      elsif start_date.to_date < Date.today && end_date.to_date >= Date.today
        msg = "Your goal is to smoke no more than #{UserDrugData.totay_target(goal_setting)} cigarette(s) today. Good luck!"
      else
        msg = nil
      end
    else
      msg = nil
    end
    msg
  end

  def user_role_name
    unless self.user_circle_roles.blank?
      if self.user_circle_roles.first.role_name == "Patient"
        "Quitter"
      else
        "Support"
      end
    else
      "N/A"
    end
  end

  def user_relationship
    if self.user_circle_roles.blank?
      "N/A"
    else
      if self.user_role_name == "Quitter"
        "N/A"
      else
        if ["Son", "Daughter", "Wife", "Husband", "Mother", "Father"].include?(self.user_circle_roles.first.relationship)
          "Family"
        elsif self.user_circle_roles.first.relationship == "Friend"
          "Friend"
        else
          "Other"
        end
      end
    end
  end

  def user_family_specific
    if self.user_relationship == "Family"
      self.user_circle_roles.first.relationship
    else
      "N/A"
    end

  end

  def save_old_screen_name
    if self.screen_name_changed?
      self.old_screen_name = self.screen_name_was
    end
  end

  def user_old_screen_name
    self.old_screen_name.blank? ? "N/A" : self.old_screen_name
  end

  def relationship_type
    #rt = self.user_circle_roles.first.relationship_type.name unless self.user_circle_roles.first.relationship_type.blank?
    rt = UserCircleRole.first.relationship_type.name unless UserCircleRole.first.relationship_type.blank?
    {"name" => "#{rt}"}
  end

  def destroy_supporters
    ucr = UserCircleRole.where(:user_id => self.id).first
    if ucr.role_id == 1
      User.joins(:user_circle_roles).where("user_circle_roles.circle_id = :circle_id AND user_circle_roles.user_id != :user_id", {circle_id: ucr.circle_id, user_id: ucr.user_id}).destroy_all
    end
    unless UserVerification.where(:email => self.email).first.blank?
      UserVerification.where(:email => self.email).first.destroy
    end
  end

  def attached_counsoller_type
    self.healthcoach_user_id && CounsellorType.joins(:users).where(users: {id: self.healthcoach_user_id}).first&.name
  end

  def destroy_activites
    Wall.where(:from_user_id => self.id).destroy_all
    @painsym = Pain.where(:user_id => self.id)
    unless @painsym.blank?
      @painsym.each do |sym|
        PainsymptomAnswer.where(:pains_id => sym.id).destroy_all
      end
    end
    if @painsym.last
      Pain.where(:user_id => self.id).destroy_all
    end
    #@forum_comment = Forum.where("from_user_id = ? AND parent_id is not null",self.id)
    #unless @forum_comment.blank?
    #@forum_comment.each do |comm|
    #  @forumcomment = Forum.where("id = ? and parent_id is null",comm.parent_id).first
    #   @forumcomment.update_attribute(:comment_count, @forumcomment.comment_count - 1)
    #end
    #end
    Forum.where(:from_user_id => self.id).destroy_all
    DepressionWidget.where(:user_id => self.id).destroy_all
    DepressionResult.where(:user_id => self.id).destroy_all
  end
  def self.get_users_with_pagination current_user, page, cond = "", per_page = PER_PAGE, is_pagination = true, basic_info = nil
    active_id = AccountStatus.active_id
    select_query = "users.id, screen_name, CASE WHEN users.account_status_id = #{active_id} THEN true ELSE false END as is_active, email, CASE WHEN users.screen_name is null THEN email ELSE screen_name END as user_name, CASE WHEN avatar_file_name is null THEN '/default_profile_pic.jpg' ELSE concat('/system/avatars/', users.id, '/small/', avatar_file_name) END as user_avatar, (CASE WHEN user_circle_roles.id is not null Then (CASE WHEN (select name from roles where roles.id = user_circle_roles.role_id) = 'Patient' THEN 'user-type-patient' ELSE 'user-type-supporter' END) ELSE '' END) as user_avatar_icon"
    if is_pagination
      users = User.joins("LEFT JOIN user_circle_roles on users.id = user_circle_roles.user_id").where(cond).order('screen_name ASC')
      if basic_info.present? && page.blank?
        member_position = users.index{|u| u.id == basic_info.to_i}
        page = ((member_position + 1)/per_page) + ((member_position + 1)%per_page > 0 ? 1 : 0)
      end
      users.paginate(:page => page, :per_page => per_page).select(select_query)
    else
      User.joins("LEFT JOIN user_circle_roles on users.id = user_circle_roles.user_id").where(cond).order('screen_name ASC').select(select_query)
    end
  end
end
