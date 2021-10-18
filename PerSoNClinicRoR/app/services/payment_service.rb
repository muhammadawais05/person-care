require 'stripe_integration/create_subscription'

class PaymentService
  def self.handle_payment params, current_user, coupon
    new.perform params, current_user, coupon
  end

  def perform params, current_user, coupon
    @params = params
    @current_user = current_user
    @coupon = coupon
    @recipient_created = false
    handle_user_subscription
  end

  private

  def handle_user_subscription
    @recipient = find_or_create_recipient
    @user = @recipient || @current_user

    if @coupon && @coupon.enterprise_subscription.percentage_off == 100
      create_enterprise_subscription_with_coupon

    else
      handle_stripe_subscription
    end
  end

  def handle_stripe_subscription
    stripe_response = StripeIntegration::CreateSubscription.new(@current_user, @user, @params, @coupon).perform

    if stripe_response[:success]
      update_user_health_coach
      send_payment_success_notification stripe_response[:invoice_id]
      send_patient_attached_notification
      send_receipent_notificaiton
    end

    stripe_response
  end

  def update_user_health_coach
    @user.update(healthcoach_user_id: @params[:specialist_id])
  end

  def send_patient_attached_notification
    hc = User.find_by(id: @user.healthcoach_user_id)
    # byebug
    SendNotification.send_patient_attached_notification(hc.email.downcase)
  end

  def send_payment_success_notification invoice_id
    subscription = Subscription.find_by(user_id: @current_user.id)
    recipt = Stripe::Invoice.retrieve(invoice_id)

    SendNotification.send_payment_success_notification(@current_user.email.downcase, recipt.invoice_pdf)
  end

  def send_receipent_notificaiton
    if @recipient_created
      SendNotification.send_patient_account_activation_notification(@recipient.email.downcase, @recipient.invitation_token, 'english')
    end
  end

  def create_enterprise_subscription_with_coupon
    subscription = create_subscription_with_coupon
    update_user_health_coach
    @coupon.update(subscription_id: subscription.id)
    send_receipent_notificaiton

    { message: 'Subscribed successfully', success: true }
  end

  def create_subscription_with_coupon
    subscription = Subscription.find_or_create_by(user_id: @user.id)
    subscription.update(
      creator_id: @current_user.id,
      enterprise_subscription_id: @coupon.enterprise_subscription.id,
      status: 'active',
      amount: 0.0
    )
    subscription
  end

  def find_or_create_recipient
    return if @params[:recipient_email] == ""

    recipient = User.find_by(email: @params[:recipient_email].downcase)
    if recipient.nil?
      recipient = User.create recipent_params
      recipient.create_circle
      @recipient_created = true
    end

    recipient
  end

  def recipent_params
    return {} if @params[:recipient_email] === ""

    {
      email: @params[:recipient_email],
      phone: @params[:recipient_phone_number],
      screen_name: first_name,
      first_name: first_name,
      last_name: last_name,
      password: SecureRandom.base64,
      invitation_token: SecureRandom.hex(55)
    }
  end

  def first_name
    return if @params[:recipient_full_name].nil?
    @params[:recipient_full_name].split(" ")[0] ? @params[:recipient_full_name].split(" ")[0] : ""
  end

  def last_name
    return if @params[:recipient_full_name].nil?
    @params[:recipient_full_name].split(" ")[1] ? @params[:recipient_full_name].split(" ")[1] : ""
  end
end
