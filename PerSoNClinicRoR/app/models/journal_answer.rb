class JournalAnswer < ActiveRecord::Base
	belongs_to :journal
	belongs_to :journal_question
end
