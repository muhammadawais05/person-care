class ForumattachmentSerializer < ActiveModel::Serializer
  attributes :forum_id, :forums_file_name, :forums_content_type, :forums_file_size, :forums_updated_at, :forums_url_original, :upload_status

  def upload_status
    if object.forums_content_type.include? "video"
      current_time = Time.now.utc
      ((current_time - object.forums_updated_at.to_time)/1.minutes) >= 1 ? "true" : "false"
    else
      return "true"
    end
  end
end
