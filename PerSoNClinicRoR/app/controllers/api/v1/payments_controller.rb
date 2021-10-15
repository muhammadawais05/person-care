class Api::V1::PaymentsController < Api::V1::BaseController
  before_action :load_coupon
  before_action :check_both_coupon_and_sponsor, only: :create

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

  def check_coupon
    promotion_code = Stripe::PromotionCode.list(code: params[:coupon_id]).data&.first
    if promotion_code.present?
      amount_off = promotion_code.coupon.amount_off.present? ? promotion_code.coupon&.amount_off/100 : nil
      percent_off = promotion_code.coupon.percent_off
      formated_response("Success", 200, nil, nil, {amount_off: amount_off, percent_off: percent_off})
    else
      render json: { message: t('api.v1.payment.coupon_not_found') }, status: 404
    end
  end

  def cancel_stripe_subscription
    if current_user&.subscription&.enterprise_subscription&.percentage_off == 100
      current_user.subscription.update(status: "inactive", enterprise_subscription_id: nil)
      render json:  { status: "canceled", code: 200, message: 'Subscription canceled' }
    elsif current_user&.subscription&.stripe_subscription_id.present? && current_user&.subscription&.status === "active"
      stripe_response = Stripe::Subscription.delete(current_user&.subscription&.stripe_subscription_id)
      current_user.subscription.update(status: "inactive")
      current_user.update(healthcoach_user_id: nil)
      if stripe_response[:status] === "canceled"
        refund_response = current_user.subscription.refund_subscription_amount
        render json:  { status: "canceled", code: 200, message: 'Subscription canceled' }
      else
        render json:  { status: "failed", code: 400, message: 'Subscription not canceled' }
      end
    else
      render json:  { status: "failed", code: 400, message: 'Subscription not found' }
    end
  end

  private
  def load_coupon
    @coupon = Coupon.includes(:enterprise_subscription).find_by(coupon: params[:sponsor_id], subscription_id: nil)
  end

  def check_both_coupon_and_sponsor
    if params[:coupon_id].present? && @params[:sponsor_id].present?
      render json: { message: t('api.v1.payment.not_allowed') }, status: 422
    end
  end

  def create_params
    params.permit(:name, :email, :address, :city, :zip, :state, :country, :coupon, :card_number, :cvv, :month, :year, :price, :recipient_full_name, :recipient_email, :recipient_phone_number, :specialist_id)
  end
end
