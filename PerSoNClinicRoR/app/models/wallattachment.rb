class Wallattachment < ActiveRecord::Base
	belongs_to :wall

	has_attached_file :wallupload,
		:url => "/system/:attachment/:id/:style/:basename.:extension",
  		:path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension"


	do_not_validate_attachment_file_type :wallupload

    def is_image?
        self.wallupload_content_type =~ %r(image)
    end

    def is_video?
        self.wallupload_content_type =~ %r(video)
    end

    def is_audio?
        self.wallupload_content_type =~ %r(audio)
    end
end
