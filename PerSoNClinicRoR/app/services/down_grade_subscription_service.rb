class DownGradeSubscriptionService
  def self.update_subscription current_user
    new.perform current_user
  end

  def perform current_user
    begin
      @user = current_user
      cancel_subscription
      customer_id = create_customer
      subscription = create_subscription customer_id
      save_subscription subscription.id

      { status: "success", code:200, message: "User Healthcoach and Subscription updated" }
    rescue Stripe::StripeError => e
      { status: "failed", code:422 ,message: e.error.message }
    end
  end

  private
  def cancel_subscription
    cancel_response = Stripe::Subscription.delete(@user.subscription.stripe_subscription_id)
    @user.subscription.update(status: "inactive")
    if cancel_response[:status] === "canceled" && (Date.today - @user&.subscription&.created_at.to_date).to_i <= 7
      charge = get_subscription_invoice_charge
      response = Stripe::Refund.create({ charge: charge, amount: (@user&.subscription&.amount*100).to_i })
    # elsif stripe_response[:status] === "canceled" && (Date.today - current_user&.subscription&.created_at.to_date).to_i <= 31
    #   refund_amount = get_refund_amount
    #   response = Stripe::Refund.create({ charge: charge, amount: get_refund_amount })
    # else
    end
  end

  def create_customer
    return @user.stripe_customer_id if @user.stripe_customer_id.present?

    customer = Stripe::Customer.create(
      {
        email: @user.email,
        name: @user.name,
      }
    )
    @user.update(stripe_customer_id: customer.id)
    customer.id
  end

  def create_subscription customer_id
    Stripe::Subscription.create(
      {
        customer: customer_id,
        items: [get_price],
      }
    )
  end

  def get_price
    @prices = Stripe::Price.list.data
    @prices.each do |price|
      product_name = Stripe::Product.retrieve(price.product).name
      if product_name === "Standard"
        @standard_subscription_price_id = price.id
        @amount = price.unit_amount / 100
        break
      end
    end
    { price: @standard_subscription_price_id }
  end

  def save_subscription stripe_subscription_id
    subscription = Subscription.find_or_create_by(user_id: @user.id)
    subscription.update(
      amount: @amount,
      stripe_subscription_id: stripe_subscription_id,
      status: 'active',
    )
    subscription.save
  end

  def get_subscription_invoice_charge
    subscription = Stripe::Subscription.retrieve(@user&.subscription&.stripe_subscription_id)
    invoice = Stripe::Invoice.retrieve(subscription&.latest_invoice)
    invoice.charge
  end

  def get_refund_amount
    number_of_subscription_days = (((Date.today - current_user&.subscription&.created_at.to_date).to_i/7).ceil)*7
    days_in_month = ((Date.current).end_of_month.to_s).split("-").last.to_i
    days_left = days_in_month - number_of_subscription_days
    amount_per_day = (current_user&.subscription&.amount / days_in_month).to_f
    refund_amount = amount_per_day * days_left
    refund_amount
  end
end
