class PainsymptomAnswer < ActiveRecord::Base
#has_many :painsymptom_questions,:class_name => "PainsymptomQuestion", :foreign_key => "painsymptom_question_id" , :dependent => :destroy
has_many :painsymptom_questions,:class_name => "PainsymptomQuestion" 
end