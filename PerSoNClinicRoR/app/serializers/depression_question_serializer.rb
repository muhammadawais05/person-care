class DepressionQuestionsSerializer < ActiveModel::Serializer
  attributes :id,:questions,:diagnostic_type
  #has_one :pain_name
end
