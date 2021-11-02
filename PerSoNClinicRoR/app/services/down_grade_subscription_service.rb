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

      { status: "success", invoice_id: subscription.latest_invoice, code:200, message: "User Healthcoach and Subscription updated" }
    rescue Stripe::StripeError => e
      { status: "failed", code:422 ,message: e.error.message }
    end
  end

  private
  def cancel_subscription
    cancel_response = Stripe::Subscription.delete(@user.subscription.stripe_subscription_id)
    @user.subscription.update(status: "inactive")
    if cancel_response[:status] === "canceled"
      response = @user.subscription.refund_subscription_amount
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
        @amount = price.unit_amount / 100.to_f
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
  end
end
