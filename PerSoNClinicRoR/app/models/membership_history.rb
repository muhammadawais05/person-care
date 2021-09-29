class MembershipHistory < ActiveRecord::Base
  belongs_to :users
  belongs_to :user_healthcoach, class_name: "User", foreign_key:"user_id"
end
