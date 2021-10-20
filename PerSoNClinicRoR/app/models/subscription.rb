class Subscription < ActiveRecord::Base
  belongs_to :user
  belongs_to :enterprise_subscription, optional: true
  has_one :coupon, dependent: :nullify

  MEMBERSHIP_HISTORY_COUNT = 3

  def cancel_stripe_subscription
    if enterprise_subscription&.percentage_off == 100
      self.update(status: "inactive", enterprise_subscription_id: nil)

    elsif stripe_subscription_id.present? && status === "active"
      stripe_response = Stripe::Subscription.delete(stripe_subscription_id)
      self.update(status: "inactive")
      user.update(healthcoach_user_id: nil)
      if stripe_response[:status] === "canceled"
        refund_subscription_amount
        true
      else
        false
      end
    else
      false
    end
  end

  def refund_subscription_amount
    if get_subscription_days <= 7
      Stripe::Refund.create({ charge: get_subscription_invoice_charge, amount: (amount*100).to_i })
    else
      Stripe::Refund.create({ charge: get_subscription_invoice_charge, amount: get_refund_amount })
    end
  end

  def get_stripe_subscription
    Stripe::Subscription.retrieve(stripe_subscription_id)
  end

  def get_subscription_invoice_charge
    subscription = Stripe::Subscription.retrieve(stripe_subscription_id)
    invoice = Stripe::Invoice.retrieve(subscription&.latest_invoice)
    invoice.charge
  end

  def get_subscription_days
    subscription_renewal_day = Time.at(Stripe::Subscription.retrieve(stripe_subscription_id).current_period_start).day
    subscription_spend_days = Date.today.day - subscription_renewal_day
    subscription_spend_days
  end

  def get_refund_amount
    number_of_subscription_days = (((Date.today - created_at.to_date).to_f/7).ceil)*7
    days_in_month = ((Date.current).end_of_month.to_s).split("-").last.to_i
    days_left = days_in_month - number_of_subscription_days
    amount_per_day = (amount / days_in_month).to_f
    refund_amount = (amount_per_day * days_left).to_i
    refund_amount
  end
end
