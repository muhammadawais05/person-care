class FromUserSerializer < ActiveModel::Serializer
 	attributes :id, :full_name, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :role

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

	def role
		if object.is_admin
			"Healthcoach"
		else
			object.roles.first.name
		end
	end

	def full_name
		object.name
	end
end
