class Api::V1::LibrariesController < Api::V1::BaseController
	def index
		data = Library.all.order("created_at DESC")
		LibraryReport.add_entry(current_user.id)
		if data.blank?
			failure_response("No records found")
		else
			success_array_response("Record found", nil, data, LibrariesSerializer)
		end
	end

	def show
		library = Library.where(id: params[:id]).first
		LibraryReport.add_library_entry(library, current_user.id)
		redirect_to library.web_link_url
	end
end
