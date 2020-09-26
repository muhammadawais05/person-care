class UserActivity < ActiveRecord::Base
	# modules = ["wall" "edit_profile" "circle_supporter" "journal" "library" "data_tracking" "progress_report" "money_jar"]
	has_many :activity_details, :dependent => :destroy

	after_create :create_data_for_reports

	def create_data_for_reports
		if self.module_name == "Library"
			if self.activity_details.blank?
				LibraryReport.create(name: nil, library_id: self.id, library_link: nil, user_id: self.user_id, library_link_click_time: nil, time_nextclick: self.end_time, enter_library_time: self.start_time)
			else
				self.activity_details.each do |ad|
					unless ad.view_start_time.blank?
						library = Library.where(id: ad.activity_attribute_id).first
						LibraryReport.create(name: library.description, library_id: self.id, library_link:library.web_link_url.blank? ? nil : library.web_link_url, user_id: self.user_id, library_link_click_time: ad.view_start_time, time_nextclick: ad.view_end_time, enter_library_time: self.start_time)						
					end
				end
			end
		elsif self.module_name == "Journal"
			write_attribute_ids = []
			read_attribute_ids = []
			if self.activity_details.blank?
				JournalReport.create(user_activity_id: self.id, user_id: self.user_id, write_attribute_ids: nil, read_attribute_ids: nil, read_attribute_count: 0, start_time: self.start_time, end_time: self.end_time, location: self.location)
			else
				self.activity_details.each do |ad|
					if ad.activity_type == "Read"
						read_attribute_ids << ad.activity_attribute_id
					else
						write_attribute_ids << ad.activity_attribute_id
					end
				end
				if !read_attribute_ids.blank? || !write_attribute_ids.blank?
					JournalReport.create(user_activity_id: self.id, user_id: self.user_id, write_attribute_ids: write_attribute_ids.join(","), read_attribute_ids: read_attribute_ids.join(","), read_attribute_count: read_attribute_ids.count, start_time: self.start_time, end_time: self.end_time, location: self.location)					
				end
			end
		end
	end
end
