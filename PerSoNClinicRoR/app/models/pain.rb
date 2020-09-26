class Pain < ActiveRecord::Base
has_many :painsymptom_questions,:class_name => "PainsymptomQuestion", :foreign_key => "pains_id" , :dependent => :destroy
has_many :painsymptom_answers,:class_name => "PainsymptomAnswer", :foreign_key => "pains_id" , :dependent => :destroy
belongs_to :painsymptom_questions

def weather_data
pain= Pain.where("id=?", self.id).first
Weather.where("forecast_date = ?",pain.scheduling_date).first
end

end
