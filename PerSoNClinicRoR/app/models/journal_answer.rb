class JournalAnswer < ActiveRecord::Base
	belongs_to :journal
	belongs_to :journal_question

	def self.goal_chart user_id, date
		result = all.joins(:journal).where(journals: {user_id: user_id}).where("journals.created_at > ?", date).group("journals.created_at").pluck("DATE(journals.created_at), Max(journal_answers.answer)")
		Hash[*result.flatten]
	end
end
