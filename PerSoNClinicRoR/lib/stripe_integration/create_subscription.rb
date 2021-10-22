module StripeIntegration
  class CreateSubscription
    require 'stripe'

    def initialize creator, current_user, params, coupon=nil
      @creator = creator
      @user = current_user
      @params = params
      @amount = 0.0
      @coupon = coupon
    end

    def perform
      begin
        payment = create_payment_method
        customer_id = create_customer
        @promo_id = @params[:coupon].present? ? promotion_code_id : nil

        attach_customer_payment payment.id, customer_id
        subscription = create_subscription customer_id, @promo_id
        @coupon_duration = subscription&.discount&.coupon&.duration
        @promotion_code_id = subscription&.discount&.promotion_code
        save_subscription subscription.id

        { success: true, invoice_id: subscription.latest_invoice }
      rescue Stripe::StripeError => e
        { success: false, message: e.error.message }
      end
    end

    private
    def promotion_code_id
      begin
        Stripe::PromotionCode.list(code: @params[:coupon]).data&.first&.id
      rescue Stripe::StripeError => e
        nil
      end
    end

    def create_stripe_coupon
      return unless @coupon
      Stripe::Coupon.create({
                              percent_off: @coupon.enterprise_subscription.percentage_off,
                              amount_off: @coupon.enterprise_subscription.amount_off,
                              duration: 'forever'
      }).id
    end

    def create_subscription customer_id, promotion_code_id
      coupon = create_stripe_coupon
      Stripe::Subscription.create(
        {
          customer: customer_id,
          items: [get_price],
          coupon: coupon,
          promotion_code: coupon.present? ? nil : promotion_code_id,
        }
      )
    end

    def get_discounted_amount amount_off, percentage_off
      discounted_amount = @amount
      if amount_off.present?
        discounted_amount = @amount - amount_off/100
      elsif percentage_off.present?
        discounted_amount = (@amount - ((percentage_off/100)*@amount)).truncate(2)
      else
        discounted_amount
      end
    end

    def get_amount
      begin
        if @coupon.present?
          get_discounted_amount @coupon.enterprise_subscription.amount_off, @coupon.enterprise_subscription.percentage_off
        elsif @promo_id.present?
          promotion_code = Stripe::PromotionCode.retrieve(@promo_id)
          if promotion_code.present?
            get_discounted_amount promotion_code.coupon.amount_off, promotion_code.coupon.percent_off
          end
        else
          @amount
        end
      rescue Stripe::StripeError => e
        @amount
      end
    end

    def save_subscription stripe_subscription_id
      subscription = Subscription.find_or_create_by(user_id: @user.id)
      subscription.update(
        creator_id: @creator.id,
        coupon_duration: @coupon_duration,
        amount: get_amount,
        stripe_subscription_id: stripe_subscription_id,
        status: 'active',
        enterprise_subscription_id: @coupon&.enterprise_subscription&.id,
        promotion_code_id: @coupon&.enterprise_subscription&.id.present? ? nil : @promotion_code_id,
        duration: @params[:months_count]
      )
      @coupon.update(subscription_id: subscription.id) if @coupon
      subscription.save
    end

    def get_price
      price = Stripe::Price.retrieve(@params[:price])
      @amount = price.unit_amount / 100.to_f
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
      return @creator.stripe_customer_id if @creator.stripe_customer_id.present?

      customer = Stripe::Customer.create(
        {
          email: @creator.email,
          name: @creator.name,
        }
      )
      @creator.update(stripe_customer_id: customer.id)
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
