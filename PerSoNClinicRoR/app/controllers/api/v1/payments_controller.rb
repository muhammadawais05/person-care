require 'stripe_integration/create_subscription'

class Api::V1::PaymentsController < Api::V1::BaseController

  def create
    stripe_response = StripeIntegration::CreateSubscription.new(current_user, create_params).perform
    render json: stripe_response.to_json, status: stripe_response[:success] ? 200 : 422
  end

  private
  def create_params
    params.permit(:name, :email, :address, :city, :zip, :state, :country, :coupon, :card_number, :cvv, :month, :year, :price)
  end
end
