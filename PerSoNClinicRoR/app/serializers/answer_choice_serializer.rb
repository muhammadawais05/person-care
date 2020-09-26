class AnswerChoiceSerializer < ActiveModel::Serializer
  attributes :id, :journal_question_id, :choice_text
end
