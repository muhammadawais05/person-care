class RecipientSerializer < ActiveModel::Serializer
  attributes :id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :account_status,:sms_subscription,
    :phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited, :subscription_amount, :subscription_duration


  def avatar_url_small
    object.avatar.url(:small)
  end

  def avatar_url_thumb
    object.avatar.url(:thumb)
  end

  def avatar_url_original
    object.avatar.url
  end

  def background_image_url
    object.background_image.url
  end

  def account_status
    object.account_status.try(:name)
  end

  def subscription_amount
    object.subscription.amount
  end

  def subscription_duration
    object.subscription.duration
  end
end
