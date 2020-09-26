 
module Api::V1::WeightlogsHelper	 
include ApplicationHelper
	def valid_pain_params(start_date, end_date)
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
