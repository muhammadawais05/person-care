class PainsymptomanswersSerializer < ActiveModel::Serializer
  attributes :id, :painsymptom_question_id, :pains_id, :answer, :painsymptom_id, :question,:question_type,:symptom_term,:symptoms,:other_symptoms,:symptoms_es
   #has_many :painsymptom_questions,:class_name => "PainsymptomQuestion", :foreign_key => "painsymptom_question_id", serializer: PainsymptomquestionSerializer
  #has_one :pain_symptom
end
