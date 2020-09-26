class Api::V1::JournalQuestionsController < Api::V1::BaseController
	def index
		data = JournalQuestion.all
		if data.blank?
			failure_response("No records found")
		else
			success_array_response("Record found", nil, data, JournalQuestionsSerializer)
		end
	end
end
