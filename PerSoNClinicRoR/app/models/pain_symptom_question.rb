class PainSymptomQuestion < ActiveRecord::Base
has_many :painsymptom_answers,:class_name => "PainsymptomAnswer", :foreign_key => "painsymptom_question_id" , :dependent => :destroy
has_many :pains,:class_name => "Pain", :foreign_key => "pains_id" , :dependent => :destroy
has_many :pains_symptoms,:class_name => "PainsSymptom" , :dependent => :destroy
end
