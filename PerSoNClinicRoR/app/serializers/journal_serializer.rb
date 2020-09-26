class JournalSerializer < ActiveModel::Serializer
  attributes :id, :title, :content, :location, :journal_questions
  # has_many :journal_answers

  def journal_questions
  	JournalQuestion.joins(:journal_answers).where("journal_answers.journal_id = ?", object.id).all.select("journal_questions.id as id, journal_questions.question_text as journal_question, journal_answers.answer as journal_answer")
  end
end
