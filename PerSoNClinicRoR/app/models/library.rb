class Library < ActiveRecord::Base
	validates :title, presence: true, length: { maximum: 100 }
	validates :author, presence: true, length: { maximum: 100 }
	validates :description, presence: true, length: { maximum: 1000 }
	# validates :cover, presence: true
  validate :avatar_is_a_image, :avatar_is_less_than_two_megabytes
	
	has_attached_file :cover, :styles => { :thumb => "50X50", :small => "200x200>" },
  		:url => "/system/:attachment/:id/:style/:basename.:extension",
  		:path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension"#,
  		#:default_url => "/noimage.jpg"
	has_attached_file :item,
		:url => "/system/:attachment/:id/:style/:basename.:extension",
		:path => ":rails_root/public/system/:attachment/:id/:style/:basename.:extension"

	validates_attachment_content_type :cover, :content_type => ["image/jpg", "image/jpeg", "image/png", "image/gif"], :message => 'Not a valid image file.'
	validates_attachment_content_type :item, :content_type => ["application/pdf"], :message => 'You can only upload pdf file insted of Location / URL'
  
  def avatar_is_a_image
    if self.cover?
      if !self.cover.content_type.match(/image/)
        errors.add(:cover, "must be an image")
      end
    end
  end

  def avatar_is_less_than_two_megabytes
    if self.cover?
      if self.cover.size > 5.megabytes
        errors.add(:cover, "must be less than 5 megabytes in size")
      end
    end
  end

  def web_link_url
    if self.link_url.blank?
      if self.item.exists?
        Rails.application.routes.default_url_options[:host].to_s+self.item.url
      else
        ""
      end
    else
      self.link_url
    end
  end

end
