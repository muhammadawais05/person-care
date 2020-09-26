class PainsymptomsSerializer < ActiveModel::Serializer
  attributes :Symptoms_name,:Symptoms_type
  #has_one :pain_symptom
end
