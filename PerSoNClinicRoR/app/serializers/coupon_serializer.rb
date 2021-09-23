class CouponSerializer < ActiveModel::Serializer
  attributes :id, :percentage_off, :amount_off

  def percentage_off
    object.enterprise_subscription.percentage_off
  end

  def amount_off
    object.enterprise_subscription.amount_off
  end
end
