class EnterpriseSubscription < ActiveRecord::Base
  has_many :subscriptions
  has_many :users, through: :subscriptions
  has_many :coupons
  validates_presence_of :name
  validates_presence_of :number_of_subscriptions

  after_create :create_coupons

  private
  def create_coupons
    coupon_list = []
    (1..number_of_subscriptions).each do |n|
      coupon_list.push({
                         enterprise_subscription_id: id,
                         coupon: SecureRandom.hex[0, 6].upcase
      })
    end
    Coupon.create(coupon_list)
  end
end
