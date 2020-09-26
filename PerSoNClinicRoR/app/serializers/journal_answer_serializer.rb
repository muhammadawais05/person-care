class JournalAnswerSerializer < ActiveModel::Serializer
  attributes :id, :journal_question_id, :answer
  # has_one :journal_question
end
