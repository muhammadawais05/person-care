module Api::V1::JournalsHelper
	def validate_journal_params(title, content, location, journal_answers)
		message = ""
		if title.blank?
			message = "Title can not be blank."
		elsif content.blank?
			message = "Content can not be blank."
		elsif journal_answers.blank?
			message = "Journal answers can not be blank."
		end
		message	
	end

	def valid_journal_params(start_date, end_date)
		if start_date.blank?
			message = "Start date can not be blank."
		elsif end_date.blank?
			message = "End date can not be blank."
		elsif !start_date.is_valid_date?
			message = "Wrong value for start date"
		elsif !end_date.is_valid_date?
			message = "Wrong value for end date"
		end
	end
end
