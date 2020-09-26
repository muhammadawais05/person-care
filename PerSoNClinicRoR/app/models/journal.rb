class Journal < ActiveRecord::Base
	belongs_to :user
	has_many :journal_answers, :dependent => :destroy

	validates :title, length: { maximum: 250, too_long: "character should not exceed more than %{count} characters." }
	validates :content, length: { maximum: 5000, too_long: "character should not exceed more than %{count} characters." }

	def first_journal_answer
		self.journal_answers.where(journal_question_id: JournalQuestion.first.id).first.answer unless self.journal_answers.where(journal_question_id: JournalQuestion.first.id).blank?
	end

	def second_journal_answer
		self.journal_answers.where(journal_question_id: JournalQuestion.second.id).first.answer unless self.journal_answers.where(journal_question_id: JournalQuestion.second.id).blank?
	end

	def third_journal_answer
		self.journal_answers.where(journal_question_id: JournalQuestion.third.id).first.answer unless self.journal_answers.where(journal_question_id: JournalQuestion.third.id).blank?
	end
end
