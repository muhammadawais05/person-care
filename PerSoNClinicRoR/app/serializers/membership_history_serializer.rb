class MembershipHistorySerializer < ActiveModel::Serializer
  attributes :id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :account_status,:sms_subscription, :phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited,:app_language,:description,:healthcoach_type, :focus, :licenses_and_certifications, :clinical_approaches, :years_of_experience, :membership_created_at, :subscription_plan_amount

  def avatar_url_small
    object.avatar.url(:small)
  end

  def avatar_url_thumb
    object.avatar.url(:thumb)
  end

  def avatar_url_original
    object.avatar.url
  end
end
