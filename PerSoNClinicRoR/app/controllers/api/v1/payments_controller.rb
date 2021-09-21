require 'stripe_integration/create_subscription'

class Api::V1::PaymentsController < Api::V1::BaseController

  def create
    if (params[:recipient_email] === "")
      stripe_response = StripeIntegration::CreateSubscription.new(current_user, current_user, create_params).perform
      render json: stripe_response.to_json, status: stripe_response[:success] ? 200 : 422
    else
      recipient = find_or_create_recipient
      stripe_response = StripeIntegration::CreateSubscription.new(current_user, recipient, create_params).perform
      if (stripe_response[:success])
        recipient.create_circle
        SendNotification.send_patient_account_activation_notification(recipient.email.downcase, recipient.invitation_token, 'english')

        render json: stripe_response.to_json, status: 200
      else
        render json: stripe_response.to_json, status: 422
      end
    end
  end

  private
  def create_params
    params.permit(:name, :email, :address, :city, :zip, :state, :country, :coupon, :card_number, :cvv, :month, :year, :price, :recipient_full_name, :recipient_email, :recipient_phone_number)
  end

  def find_or_create_recipient
    recipient = User.find_by(email: params[:recipient_email].downcase)
    recipient = User.create recipent_params if recipient.nil?
    recipient
  end

  def recipent_params
    random_password = SecureRandom.base64
    {
      email: params[:recipient_email],
      phone: params[:recipient_phone_number],
      screen_name: first_name,
      first_name: first_name,
      last_name: last_name,
      password: random_password,
      invitation_token: SecureRandom.hex(55)
    }
  end

  def first_name
    return if params[:recipient_full_name].nil?
    params[:recipient_full_name].split(" ")[0] ? params[:recipient_full_name].split(" ")[0] : ""
  end

  def last_name
    return if params[:recipient_full_name].nil?
    params[:recipient_full_name].split(" ")[1] ? params[:recipient_full_name].split(" ")[1] : ""
  end
end
