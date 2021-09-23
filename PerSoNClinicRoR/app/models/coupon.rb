class Coupon < ActiveRecord::Base
  belongs_to :enterprise_subscription
  belongs_to :subscription, optional: true
  validates_presence_of :coupon
end
