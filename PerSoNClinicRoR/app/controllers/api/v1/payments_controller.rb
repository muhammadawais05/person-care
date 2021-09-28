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
    if current_user&.subscription&.stripe_subscription_id.present?
      stripe_response = Stripe::Subscription.delete(current_user&.subscription&.stripe_subscription_id)
      current_user.subscription.destroy

      render json: stripe_response.to_json, status: stripe_response[:status] ? 200 : 422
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
end
