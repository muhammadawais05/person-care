class JournalQuestion < ActiveRecord::Base
	belongs_to :answer_type
	has_many :answer_choices
	has_many :journal_answers
end
