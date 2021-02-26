class LibrariesSerializer < ActiveModel::Serializer
  attributes :id, :title, :author, :description, :link_url, :cover_url_small, :cover_url_thumb, :cover_url_original, :content_url, :data_url

  def cover_url_small
		object.cover.present? ? object.cover.url(:small) : nil
	end

	def cover_url_thumb
		object.cover.present? ?  object.cover.url(:thumb) : nil
	end

	def cover_url_original
		object.cover.present? ? object.cover.url : nil
	end

	def content_url
		object.item.url
	end

	# def access_token
 #    	serialization_options[:access_token]
 #  	end

	def data_url
		unless object.web_link_url.blank?
			access_token = OauthAccessToken.where(:resource_owner_id => current_user.id).last.token
			"#{Rails.application.routes.default_url_options[:host]}/api/v1/libraries/#{object.id}.json?access_token=#{access_token}"
		end
	end
end
