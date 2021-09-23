class Subscription < ActiveRecord::Base
  belongs_to :user
  belongs_to :enterprise_subscription, optional: true
  has_one :coupon, dependent: :nullify
end
