class JournalQuestionsSerializer < ActiveModel::Serializer
  attributes :id, :question_text
  has_one :answer_type
  has_many :answer_choices
end
