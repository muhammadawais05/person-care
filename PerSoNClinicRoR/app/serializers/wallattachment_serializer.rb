class WallattachmentSerializer < ActiveModel::Serializer
  attributes :wallupload_file_name, :wallupload_content_type, :wallupload_file_size, :wallupload_updated_at, :wallupload_url_original, :upload_status

  def upload_status
    if object.wallupload_content_type.include? "video"
      current_time = Time.now.utc
      ((current_time - object.wallupload_updated_at.to_time)/1.minutes) >= 1 ? "true" : "false"
    else
      return "true"
    end
  end
end
