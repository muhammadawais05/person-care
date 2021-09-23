module StripeIntegration
  class CreateSubscription
    require 'stripe'

    def initialize creator, current_user, params
      @creator = creator
      @user = current_user
      @params = params
      @amount = 0.0
    end

    def perform
      begin
        payment = create_payment_method
        customer_id = create_customer
        promo_id = @params[:coupon].present? ? promotion_code_id : nil

        attach_customer_payment payment.id, customer_id
        subscription = create_subscription customer_id, promo_id
        @coupon_duration = subscription&.discount&.coupon&.duration
        @promotion_code_id = subscription&.discount&.promotion_code
        save_subscription subscription.id

        { success: true }
      rescue Stripe::StripeError => e
        { success: false, message: e.error.message }
      end
    end

    private
    def promotion_code_id
      Stripe::PromotionCode.list(code: @params[:coupon]).data.empty? ? 0 : Stripe::PromotionCode.list(code: @params[:coupon]).data[0].id
    end

    def create_subscription customer_id, promotion_code_id
      Stripe::Subscription.create(
        {
          customer: customer_id,
          items: [get_price],
          promotion_code: promotion_code_id,
        }
      )
    end

    def save_subscription stripe_subscription_id
      subscription = Subscription.find_or_create_by(user_id: @user.id)
      subscription.creator_id = @creator.id
      subscription.coupon_duration = @coupon_duration
      subscription.promotion_code_id = @promotion_code_id
      subscription.amount = @amount
      subscription.stripe_subscription_id = stripe_subscription_id
      subscription.save
    end

    def get_price
      price = Stripe::Price.retrieve(@params[:price])
      @amount = price.unit_amount / 100
      { price: price.id }
    end

    def attach_customer_payment payment_id, customer_id
      response = Stripe::PaymentMethod.attach(
        payment_id,
        {
          customer: customer_id
        }
      )

      Stripe::Customer.update(
        customer_id,
        invoice_settings: {
          default_payment_method: payment_id
        }
      )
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

    def create_payment_method
      Stripe::PaymentMethod.create(
        {
          type: 'card',
          billing_details: {
            address: {
              city: @params[:city],
              country: @params[:country],
              line1: @params[:address],
              postal_code: @params[:zip],
              state: @params[:state]
            },
            email: @params[:email],
            name: @params[:name]
          },
          card: {
            number: @params[:card_number],
            exp_month: @params[:month],
            exp_year: @params[:year],
            cvc: @params[:cvv],
          },
        }
      )
    end
  end
end
