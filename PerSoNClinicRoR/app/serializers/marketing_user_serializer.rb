class MarketingUserSerializer < ActiveModel::Serializer
    attributes :id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :account_status,:sms_subscription,
    :phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited, :is_user_subscribtion_exists, :healthcoach_user_name, :counsellor_type

    def counsellor_type
        object.attached_counsoller_type
    end

    def healthcoach_user_name
        user_healthcoach_name = User.find_by(id: object.healthcoach_user_id)
        user_healthcoach_name.name
    end

    def is_user_subscribtion_exists
        object.subscription.present? and object.subscription.status == 'active'
    end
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
end
