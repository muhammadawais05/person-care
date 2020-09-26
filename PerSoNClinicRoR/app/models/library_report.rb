class LibraryReport < ActiveRecord::Base
	def self.add_entry(user_id)
		# LibraryReport.create(user_id: user_id, enter_library_time: Time.now)
	end

	def self.add_library_entry(library, user_id)
		# LibraryReport.create(name: library.description, library_id: library.id, library_link:library.web_link_url, user_id: user_id, library_link_click_time: Time.now)
	end
end
