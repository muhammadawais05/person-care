
#$ rails generate model Product name:string description:text
include Api::V1::PainHelper
class Api::V1::PainController < Api::V1::BaseController
@climate= nil
@place=nil  
@max_temp = nil
@min_temp = nil  
@humidity=nil
@pressure_metric=nil
@pressure_imperial=nil

def pain_list
                pains = PainName.all
                #data = {:painname => PainName.as_json(only:[:name])}
                if pains.blank?
			failure_response("No records found pain list")
		else
                        success_array_response("Sucess", nil, pains, PainsSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
	         end
                #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: "sucess"}            
                #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
                

end

def pains_symptoms_main
                symptoms = PainsSymptom.where("symptoms_type  = 'main'")
        if symptoms.blank?
            failure_response("No records found for symptoms")
        else
                        success_array_response("Sucess", nil, symptoms, PainssymptomsSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: symptoms.as_json}
             end
end


def pains_symptoms_sub
                symptoms_sub = PainsSymptom.where("symptoms_type  = 'sub' AND Parent_ID = ?",params[:id])
        if symptoms_sub.blank?
            failure_response("No records found for symptoms")
        else
                        success_array_response("Sucess", nil, symptoms_sub, PainssymptomsSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: symptoms_sub.as_json}
             end
end




def pain_symptoms
               symptoms = PainSymptom.all
		if symptoms.blank?
			failure_response("No records found for symptoms")
		else
                        success_array_response("Sucess", nil, symptoms, PainsymptomsSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: symptoms.as_json}
	         end
end


def painsymptoms_list

               sym = PainsSymptom.where("symptoms_type  = 'sub'")
		if sym.blank?
			failure_response("No records found for symptoms")
		else
                        success_array_response("Sucess", nil, sym, PainssymptomsSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: symptoms.as_json}
	         end
end

def pain_types
               types = PainType.all
		if types.blank?
			 failure_response("No records found for Pain Types")
                  # render :json => {status: "failure", code: 422,  message: "No Record found", meta:nil, data: nil}
	        else
                        success_array_response("Success", nil, types, PaintypeSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: painstypes.as_json}
                   #  data =  types.as_json(only:[:id, :pain_type,:description ])
              #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
	         end
end


def painsymptom_questions_list
               questionslists = PainsymptomQuestion.where("question_type = ?",params[:question_type]).order("id ASC")
        if questionslists.blank?
            failure_response("No records found for symptoms Questions")
        else
                        success_array_response("Success", nil, questionslists, PainsymptomquestionSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: questionslists.as_json}
             end
end



def painsymptom_answer_list
               
  ans = PainsymptomQuestion.joins("INNER JOIN painsymptom_answers on painsymptom_answers.painsymptom_question_id = painsymptom_questions.id  LEFT JOIN  pains_symptoms on  pains_symptoms.id = painsymptom_answers.painsymptom_id").select("pains_symptoms.symptoms,pains_symptoms.symptoms_es, painsymptom_answers.id, painsymptom_answers.painsymptom_question_id, painsymptom_answers.pains_id, painsymptom_answers.answer,painsymptom_answers.other_symptoms, painsymptom_answers.painsymptom_id,painsymptom_questions.question,painsymptom_questions.question_es,painsymptom_questions.question_type,painsymptom_questions.symptom_term").where("painsymptom_answers.painsymptom_id = painsymptom_questions.question_type AND painsymptom_answers.painsymptom_question_id = painsymptom_questions.id AND painsymptom_answers.pains_id = ?",params[:pains_id]).order("painsymptom_questions.id ASC")

        if ans.blank?
            failure_response("No records found for symptoms Questions and Answers")
        else
                        success_array_response("Sucess", nil, ans, PainsymptomanswersSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: ans.as_json}
             end
end



def get_painsymptom_answer

         answ = PainsymptomQuestion.joins("INNER JOIN painsymptom_answers on painsymptom_answers.painsymptom_question_id = painsymptom_questions.id  LEFT JOIN  pains_symptoms on  pains_symptoms.id = painsymptom_answers.painsymptom_id").select("pains_symptoms.symptoms, pains_symptoms.symptoms_es,painsymptom_answers.id, painsymptom_answers.painsymptom_question_id, painsymptom_answers.pains_id, painsymptom_answers.answer,painsymptom_answers.other_symptoms, painsymptom_answers.painsymptom_id,painsymptom_questions.question,painsymptom_questions.question_es,painsymptom_questions.question_type,painsymptom_questions.symptom_term").where("painsymptom_answers.painsymptom_id = painsymptom_questions.question_type AND painsymptom_answers.painsymptom_question_id = painsymptom_questions.id AND painsymptom_answers.pains_id = ?",params[:pains_id]).order("painsymptom_questions.id ASC")
       
        if answ.blank?
            failure_response("No records found for symptoms Questions and Answers")
        else
                        success_array_response("Sucess", nil, answ, PainsymptomanswersSerializer)
                        #render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: ans.as_json}
             end
end




def pains_widget    
     
 data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:scheduling_date]).strftime("%Y-%m-%d"),params[:location_key]).first 
          
      if data             
          @climate= data.weather_category 
          @place=data.city
          @max_temp = data.max_temperature
          @min_temp = data.min_temperature
          @humidity=data.humidity
          @pressure_metric=data.pressure_metric
          @pressure_imperial=data.pressure_imperial 
       end

      healthcoach_user_id= nil
      healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id
   
      pain = Pain.new({
		      name: params[:name],
		      location: params[:location], 
		      pain_type: params[:pain_type], 
		      pain_symptoms: params[:pain_symptoms], 
		      pain_level: params[:pain_level], 		 
		      scheduling_date: params[:scheduling_date], 
                      scheduling_time: params[:scheduling_time], 
		      user_id: params[:user_id],
		      status: 'active',
		      healthcoach_indicator: params[:healthcoach_indicator],
                      location_key: params[:location_key],
                      description: nil,  
                      climate_name: @climate,
                      city: @place,
                      healthcoach_user_id: healthcoach_user_id,
                      max_temperature: @max_temp,
                      min_temperature: @min_temp,
                      humidity: @humidity,
                      pressure_metric: @pressure_metric,
                      pressure_imperial: @pressure_imperial,
                      lat_long: params[:lat_long],  
		      created_at: DateTime.now
		    })

		if pain.save

			render :json => {status: "success", code: 200,  message: "Pains Inserted successfully.", meta: nil, data:nil}
		else
			render :json => {status: "failure", code: 422,  message: pain.errors, data: nil}

		end
	
end


def pains_insert
       data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:scheduling_date]).strftime("%Y-%m-%d"),params[:location_key]).first 
         
        if data             
          @climate= data.weather_category 
          @place=data.city
          @max_temp = data.max_temperature
          @min_temp = data.min_temperature
          @humidity=data.humidity
          @pressure_metric=data.pressure_metric
          @pressure_imperial=data.pressure_imperial 
       end

          healthcoach_user_id= nil
	  healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id
                     
      pain = Pain.new({
              name: params[:name],
              location: params[:location],
              pain_type: params[:pain_type],
              pain_symptoms: params[:pain_symptoms],
              pain_level: params[:pain_level],
              other_symptoms: params[:other_symptoms],
              other_type: params[:other_type],
              description: params[:description],
              scheduling_date: params[:scheduling_date],
              scheduling_time: params[:scheduling_time],
              user_id: params[:user_id],
              status: 'active',
              healthcoach_indicator: params[:healthcoach_indicator],
              healthcoach_user_id: healthcoach_user_id,
              location_key: params[:location_key],
              climate_name: @climate,
              city: @place,
              max_temperature: @max_temp,
              min_temperature: @min_temp,
              humidity: @humidity,
              pressure_metric: @pressure_metric,
              pressure_imperial: @pressure_imperial,
              lat_long: params[:lat_long],    
              created_at: DateTime.now
              })

		 if pain.save
                    render :json => {status: "success", code: 200,  message: "Pains Inserted successfully.", meta: nil, data:nil}
                  else
                    render :json => {status: "failure", code: 422,  message: pain.errors, data: nil}
               end
	
end


  
def painsinsert
         data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:scheduling_date]).strftime("%Y-%m-%d"),params[:location_key]).first
            
        if data             
           @climate= data.weather_category
           @place=data.city  
           @max_temp = data.max_temperature
           @min_temp = data.min_temperature 
           @humidity=data.humidity
           @pressure_metric=data.pressure_metric
           @pressure_imperial=data.pressure_imperial      
        end

      healthcoach_user_id= nil
      healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id
                     
      pain = Pain.new({
              name: params[:name],
              location: params[:location],
              pain_type: params[:pain_type],
              pain_symptoms: params[:pain_symptoms],
              pain_level: params[:pain_level],
              other_symptoms: params[:other_symptoms],
               other_type: params[:other_type],
              description: params[:description],
              scheduling_date: params[:scheduling_date],
                      scheduling_time: params[:scheduling_time],
              user_id: params[:user_id],
              status: 'active',
              healthcoach_indicator: params[:healthcoach_indicator],
                      healthcoach_user_id: healthcoach_user_id,
                      location_key: params[:location_key],
                     lat_long: params[:lat_long], 
                      climate_name: @climate,
                      city: @place,
                      max_temperature: @max_temp,  
                      min_temperature: @min_temp,
                      humidity: @humidity,
                      pressure_metric: @pressure_metric,
                      pressure_imperial: @pressure_imperial,
              created_at: DateTime.now
            })


               if pain.save
                   if params[:symptom_ans].blank?
                             if params[:other_symptoms_ans].blank?
                                                        render :json => {status: "success", code: 200,  message: "Pains Inserted successfully.", meta: nil, data:nil}                                   
                                                      else
                                                        @others =   params[:other_symptoms_ans].split(";")
                                                        other_len = @others.length
                                                         @start_count = 0
                                                          @others.each do |inde|
                               get_value = inde.split("~")
                               other_sym = PainsymptomAnswer.new({
                                          pains_id: pain.id.to_i,
                                          painsymptom_question_id: get_value[0],
                                          answer: get_value[1],
                                          attribute_type: get_value[2],
                                          status: 'active',
                                          painsymptom_id: get_value[3],
                                                                              other_symptoms: get_value[4],
                                          created_at: DateTime.now,
                                          updated_at: DateTime.now
                                        })  
                                 @start_count += 1
                                                                if other_sym.save
                                              if @start_count == other_len
                                                                    render :json => {status: "success", code: 200,  message: "Pains Inserted successfully.", meta: nil, data:nil}                               end
                                                                end
                                                             end
                                  end
        
                   else
                           #params[:symptom_ans]

                 @values =  params[:symptom_ans].split(";")
                 len = @values.length
                 puts len
                 @start = 0
                     @values.each do |ind|
                       value = ind.split("~")
                       question = value[0]
                       ans = value[1]
                       att_type = value[2]
                       sym_id = value[3]
                        sym = PainsymptomAnswer.new({
                                          pains_id: pain.id.to_i,
                                  painsymptom_question_id: question.to_i,
                                  answer: ans.to_s,
                                  attribute_type: att_type.to_s,
                                  status: 'active',
                                  painsymptom_id: sym_id.to_i,
                                  created_at: DateTime.now,
                                  updated_at: DateTime.now
                                })  
                       @start += 1
                       if sym.save
                             if @start == len
                                                     if params[:other_symptoms_ans].blank?
                                                        render :json => {status: "success", code: 200,  message: "Pains Inserted successfully.", meta: nil, data:nil}                                   
                                                      else
                                                        @others =   params[:other_symptoms_ans].split(";")
                                                        other_len = @others.length
                                                         @start_count = 0
                                                          @others.each do |inde|
                               get_value = inde.split("~")
                               other_sym = PainsymptomAnswer.new({
                                          pains_id: pain.id.to_i,
                                          painsymptom_question_id: get_value[0],
                                          answer: get_value[1],
                                          attribute_type: get_value[2],
                                          status: 'active',
                                          painsymptom_id: get_value[3],
                                          other_symptoms: get_value[4],
                                          created_at: DateTime.now,
                                          updated_at: DateTime.now
                                        })  
                                 @start_count += 1
                                                                if other_sym.save
                                              if @start_count == other_len
                                                                    render :json => {status: "success", code: 200,  message: "Pains Inserted successfully.", meta: nil, data:nil}                               end
                                                                end
                                                             end
                                  end
                             else
                             end
                       end
                      end
                   end
                else
        render :json => {status: "failure", code: 422,  message: pain.errors, data: nil}
               end
    
end



def painupdate
  data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:scheduling_date]).strftime("%Y-%m-%d"),params[:location_key]).first
          
        if data             
           @climate = data.weather_category
           @place = data.city  
           @max_temp = data.max_temperature
           @min_temp = data.min_temperature 
           @humidity=data.humidity
           @pressure_metric=data.pressure_metric
           @pressure_imperial=data.pressure_imperial      
        end
                healthcoach_user_id= nil
                healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id
    
               @user_pain = Pain.where('ID = ?',params[:ID])
               @user_pain.update_all(status: "Inactive")
               
           pain = Pain.new({
                      name: params[:name],
                      location: params[:location],
                      pain_type: params[:pain_type],
                      pain_symptoms: params[:pain_symptoms],
                      pain_level: params[:pain_level],
                      other_symptoms: params[:other_symptoms],
                      other_type: params[:other_type],
                      description: params[:description],
                      scheduling_date: params[:scheduling_date],
                      scheduling_time: params[:scheduling_time],
                      user_id: params[:user_id],
                      status: 'active',
                      healthcoach_indicator: params[:healthcoach_indicator],
                      healthcoach_user_id: healthcoach_user_id,
                      location_key: params[:location_key],
                      lat_long: params[:lat_long], 
                      climate_name: @climate ,
                      city: @place,
                      max_temperature: @max_temp,  
                      min_temperature: @min_temp,
                      humidity: @humidity,
                      pressure_metric: @pressure_metric,
                      pressure_imperial: @pressure_imperial,
              created_at: DateTime.now
           })

         if pain.save
                   if params[:symptom_ans].blank?
                             if params[:other_symptoms_ans].blank?
                                                        render :json => {status: "success", code: 200,  message: "Pains successfully Updated.", meta: nil, data:nil}                                   
                                                      else
                                                        @others =   params[:other_symptoms_ans].split(";")
                                                        other_len = @others.length
                                                         @start_count = 0
                                                          @others.each do |inde|
                               get_value = inde.split("~")
                               other_sym = PainsymptomAnswer.new({
                                          pains_id: pain.id.to_i,
                                          painsymptom_question_id: get_value[0],
                                          answer: get_value[1],
                                          attribute_type: get_value[2],
                                          status: 'active',
                                          painsymptom_id: get_value[3],
                                                                              other_symptoms: get_value[4],
                                          created_at: DateTime.now,
                                          updated_at: DateTime.now
                                        })  
                                 @start_count += 1
                                                                if other_sym.save
                                              if @start_count == other_len
                                                                    render :json => {status: "success", code: 200,  message: "Pains successfully Updated.", meta: nil, data:nil}                               end
                                                                end
                                                             end
                                  end
        
                   else
                 @values =   params[:symptom_ans].split(";")
                 len = @values.length
                 puts len
                 @start = 0
                     @values.each do |ind|
                       value = ind.split("~")
                       question = value[0]
                       ans = value[1]
                       att_type = value[2]
                       sym_id = value[3]
                        sym = PainsymptomAnswer.new({
                                          pains_id: pain.id.to_i,
                                  painsymptom_question_id: question.to_i,
                                  answer: ans.to_s,
                                  attribute_type: att_type.to_s,
                                  status: 'active',
                                  painsymptom_id: sym_id.to_i,
                                  created_at: DateTime.now,
                                  updated_at: DateTime.now
                                })  
                       @start += 1
                       if sym.save
                             if @start == len
                                                     if params[:other_symptoms_ans].blank?
                                                        render :json => {status: "success", code: 200,  message: "Pains successfully Updated.", meta: nil, data:nil}                                   
                                                      else
                                                        @others =   params[:other_symptoms_ans].split(";")
                                                        other_len = @others.length
                                                         @start_count = 0
                                                          @others.each do |inde|
                               get_value = inde.split("~")
                               other_sym = PainsymptomAnswer.new({
                                          pains_id: pain.id.to_i,
                                          painsymptom_question_id: get_value[0],
                                          answer: get_value[1],
                                          attribute_type: get_value[2],
                                          status: 'active',
                                          painsymptom_id: get_value[3],
                                                                              other_symptoms: get_value[4],
                                          created_at: DateTime.now,
                                          updated_at: DateTime.now
                                        })  
                                 @start_count += 1
                                                                if other_sym.save
                                              if @start_count == other_len
                                                                    render :json => {status: "success", code: 200,  message: "Pains successfully Updated.", meta: nil, data:nil}                               end
                                                                end
                                                             end
                                  end
                             else
                             end
                       end
                      end
                   end
                else
        render :json => {status: "failure", code: 422,  message: pain.errors, data: nil}
               end
    
end







def pain_update
    
      data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:scheduling_date]).strftime("%Y-%m-%d"),params[:location_key]).first 
           climate = nil
            place = nil
            max_temp = nil
            min_temp = nil
      if data             
          climate= data.weather_category 
          place=data.city
          max_temp = data.max_temperature
          min_temp = data.min_temperature
       end
               @user_pain = Pain.where('ID = ?',params[:ID])
               @user_pain.update_all(status: "Inactive")

               healthcoach_user_id= nil
	       healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id
               pain = Pain.new({
                     name: params[:name],
                     location: params[:location],
                     pain_type: params[:pain_type],
                     pain_symptoms: params[:pain_symptoms],
                     pain_level: params[:pain_level],
                     other_symptoms: params[:other_symptoms],
                     other_type: params[:other_type],
                     description: params[:description],
                     scheduling_date: params[:scheduling_date],
                     scheduling_time: params[:scheduling_time],
                     user_id: params[:user_id],
                     status: 'active',
                     healthcoach_indicator: params[:healthcoach_indicator],
                     healthcoach_user_id: healthcoach_user_id,
                     location_key: params[:location_key],
                     climate_name: climate,
                     city: place,
                     max_temperature: max_temp,
                     min_temperature: min_temp,
                    lat_long: params[:lat_long],  
                     created_at: DateTime.now
           })

		 if pain.save
                    render :json => {status: "success", code: 200,  message: "Pains Updated successfully.", meta: nil, data:nil}
                 else
                    render :json => {status: "failure", code: 422,  message: pain.errors, data: nil}
                 end
	
end

def weathers_forecast
   weathers = Weather.new({			 
			forecast_date: params[:forecast_date],
                        location_key: params[:location_key],
			zipcode: params[:zipcode],
                        city: params[:city],
			weather_category: params[:weather_category], 			
			max_temperature: params[:max_temperature], 
			min_temperature: params[:min_temperature], 
			indices: params[:indices], 
			pain_name: params[:pain_name], 
			pain_value: params[:pain_value], 
			pain_ascending: params[:pain_ascending], 
			pain_category: params[:pain_category],
                        pressure_metric: params[:pressure_metric],
                        pressure_imperial: params[:pressure_imperial],
                        humidity: params[:humidity],
			created_at: DateTime.now
			 })

                if weathers.save
			render :json => {status: "success", code: 200,  message: "Weathers successfully Updated.", meta: nil,data:nil}
		else
			render :json => {status: "failure", code: 422,  message: weathers.errors, data: nil}

		end
end

  
def userpain_list
         message =  valid_pain_params(params[:start_date], params[:end_date])               

        if message.blank?                   
            start_date = DateTime.strptime(params[:start_date], "%m/%d/%Y").beginning_of_day
            end_date = DateTime.strptime(params[:end_date], "%m/%d/%Y").end_of_day
            time_zone = current_user.time_zone
            #healthcoach_ind = "0"
            #healthcoach_ind  = User.where("Id = ?", current_user.id).first.healthcoach_indicator
            data = Pain.select(:id, :name,:scheduling_date,:scheduling_time,:name, :pain_level,:pain_symptoms,:other_symptoms,:pain_type,:other_type,:location,:description,:climate_name,:city, :max_temperature, :min_temperature, :created_at,:location_key).order("scheduling_date DESC,scheduling_time DESC").where(:user_id => current_user.id,:scheduling_date => start_date..end_date, :status => 'active').group_by{|j| j.scheduling_date.in_time_zone(time_zone).to_date} 
           if data.blank? 
               render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
	    else            
               render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data:data}
	   end
        else
         render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        end
 end
 
def pain_detailsbyid	                             
		 
		pain =  Pain.where("id= ?",params[:id]).first
		if pain.blank?			 
			 render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
		else			
			  #data =  pain.as_json(only:[:id, :name,:scheduling_date,:scheduling_time,:name, :pain_level,:pain_symptoms,:pain_type,:location,:description,:climate_name,:city,:location_key])
                      render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: pain.as_json}
		end
  end
  
  
 def pain_reports
                 type = params[:reporttype]                                     
		 end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
		 start_date = end_date - type.to_i.days	
                 start_date1= start_date.strftime("%Y-%m-%d")	
                 end_date1= end_date.strftime("%Y-%m-%d")      
		pain =  Pain.where("user_id= ? AND scheduling_date  BETWEEN ? AND ? AND status= ?",current_user.id,start_date1,end_date1,'active') 
		if pain.blank?			 
			 render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
		else			
			  data =  pain.as_json(only:[:name,:pain_level,:scheduling_time, :scheduling_date])
              render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
		end
  end

def pain_reportslist                 
         type = params[:reporttype]                                     
         end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
         start_date = end_date - type.to_i.days    
                 start_date1= start_date.strftime("%Y-%m-%d")    
                 end_date1= end_date.strftime("%Y-%m-%d")
                # healthcoach_ind = "0"
         #healthcoach_ind  = User.where("Id = ?", current_user.id).first.healthcoach_indicator      
         pain =  Pain.where("user_id= ? AND scheduling_date  BETWEEN ? AND ? AND status= ?",current_user.id,start_date1,end_date1,'active').order("scheduling_date DESC, scheduling_time DESC")   
		if pain.blank?			 
			 render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
		else			
			  data =  pain.as_json(only:[:id, :name,:scheduling_date,:scheduling_time,:name,  :other_type,:other_symptoms, :pain_level,:pain_symptoms,:pain_type,:location,:description,:climate_name,:city,:location_key])
              render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
		end
  end

def weathers_forecast_update
               @Weather_data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:forecast_date]).strftime("%Y-%m-%d"),params[:location_key])
               @Weather_data.update_all(humidity: params[:humidity],pressure_metric: params[:pressure_metric],pressure_imperial: params[:pressure_imperial])
               render :json => {status: "success", code: 200,  message: "Record updated successfully", meta:nil, data:nil}
end
 

def weather_list              
             weather = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:forecast_date]).strftime("%Y-%m-%d"),params[:location_key])
            if weather.blank?                     
                render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
	    else
               data = weather.as_json(only:[:location_key,:forecast_date,:zipcode, :weather_category,:city,:max_temperature,:min_temperature,:indices,:pain_name,:pain_value,:pain_ascending,:pain_category
],methods: [:avatar_url_small])
                render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
	       
	    end
 end


def weather_forecastlist 
         time_zone = current_user.time_zone
         start_date= DateTime.parse(params[:start_date]).strftime("%Y-%m-%d")
	 end_date= DateTime.parse(params[:end_date]).strftime("%Y-%m-%d")
         location = params[:location_key]
         data = Weather.select(:id, :location_key,:forecast_date,:weather_category,:city,:indices,:pain_name,:pain_value,:max_temperature,:min_temperature,:pressure_metric,:pressure_imperial,:humidity).order("forecast_date ASC, indices ASC")
		  .where(:forecast_date =>  start_date..end_date, :location_key => location).group_by{|j|j.forecast_date.in_time_zone(time_zone).to_date}           
            
            if data.blank?                     
                render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
	    else
               render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data:data}	       
	    end
  end 

  def email_pain_report
                 type = params[:reporttype]    
                 email = params[:email]  
                 healthcoach_ind = params[:healthcoach_indicator]                                   
                 end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
                 start_date = end_date - type.to_i.days    
                 start_date1= start_date.strftime("%Y-%m-%d")    
                 end_date1= end_date.strftime("%Y-%m-%d")                     
         SendNotification.email_pain_report(email,start_date1,end_date1,current_user.id,healthcoach_ind)   
         render :json => {status: "success", code: 200,  message: "Report shared successfully", meta:nil, data:"Report shared successfully"}     
  end

def weather_bycity                                  
        
        weatherdata = Weather.where("forecast_date = ? AND city = ?",DateTime.parse(params[:forecast_date]).strftime("%Y-%m-%d"),params[:city]).first
        if weatherdata            
            render :json => {status: "success", code: 200,  message: "Record found", meta:nil,  data: weatherdata.as_json }
        else            
            weatherdata = Weather.where("city = ? and location_key is not null",params[:city]).first
            render :json => {status: "success", code: 200,  message: "No Record found", meta:nil, data: weatherdata.as_json }
            end
  end

end
