class AnswerType < ActiveRecord::Base
	has_many :journal_questions
end
