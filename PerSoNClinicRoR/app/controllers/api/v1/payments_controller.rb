class Api::V1::PaymentsController < Api::V1::BaseController
  before_action :load_coupon

  def create
    result = PaymentService.handle_payment params, current_user, @coupon
    render json: result.to_json, status: result[:success] ? 200 : 422
  end

  def check_sponser
    if @coupon.present?
      success_response("Success", nil, @coupon, CouponSerializer)
    else
      render json: { message: t('api.v1.payment.sponsor_not_found') }, status: 404
    end
  end

  def cancel_stripe_subscription
    if current_user&.subscription&.stripe_subscription_id.present? && current_user&.subscription&.status === "active"
      charge = get_subscription_invoice_charge
      stripe_response = Stripe::Subscription.delete(current_user&.subscription&.stripe_subscription_id)
      current_user.subscription.update(status: "inactive")

      if stripe_response[:status] === "canceled" && (Date.today - current_user&.subscription&.created_at.to_date).to_i <= 7
        response = Stripe::Refund.create({ charge: charge, amount: (current_user&.subscription&.amount*100).to_i })
        render json: response.to_json, status: response[:status] ? 200 : 422
      # elsif stripe_response[:status] === "canceled" && (Date.today - current_user&.subscription&.created_at.to_date).to_i <= 31
      #   refund_amount = get_refund_amount
      #   response = Stripe::Refund.create({ charge: charge, amount: refund_amount })
      #   render json: response.to_json, status: response[:status] ? 200 : 422
      else
        render json: stripe_response.to_json, status: stripe_response[:status] ? 200 : 422
      end

    else
      render json:  { status: "failed", code: 400, message: 'Subscription not found' }
    end
  end

  private
  def load_coupon
    @coupon = Coupon.includes(:enterprise_subscription).find_by(coupon: params[:sponsor_id], subscription_id: nil)
  end

  def create_params
    params.permit(:name, :email, :address, :city, :zip, :state, :country, :coupon, :card_number, :cvv, :month, :year, :price, :recipient_full_name, :recipient_email, :recipient_phone_number, :specialist_id)
  end

  def get_subscription_invoice_charge
    subscription = Stripe::Subscription.retrieve(current_user&.subscription&.stripe_subscription_id)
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
