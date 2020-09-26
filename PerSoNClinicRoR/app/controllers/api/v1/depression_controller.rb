include Api::V1::PainHelper
class Api::V1::DepressionController < Api::V1::BaseController
 
@climate= nil
@place=nil  
@max_temp = nil
@min_temp = nil  
@humidity=nil
@pressure_metric=nil
@pressure_imperial=nil

def dep_questions
        questions = DepressionQuestion.all
        if questions.blank?
		failure_response("No records found Depression Questions")
	else
                success_array_response("Success", nil, questions, DepressionQuestionsSerializer)

         end
            
end


def depression_widgets    
     
 data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:depression_date]).strftime("%Y-%m-%d"),params[:location_key]).first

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

              depression = DepressionWidget.new({
			      depression_level: params[:depression_level],		      
			      depression_date: params[:depression_date], 
			      depression_time: params[:depression_time], 
			      user_id: params[:user_id],		      
			      healthcoach_indicator: params[:healthcoach_indicator],
			      healthcoach_user_id: healthcoach_user_id,
			      location_key: params[:location_key],
			      location_city: @place, 
			      description: params[:description],
			      widget_entry: params[:widget_entry],		  
			      weather_name: @climate, 
                              max_temperature: @max_temp,
                              min_temperature: @min_temp,
                              humidity: @humidity,
                              pressure_metric: @pressure_metric,
                              pressure_imperial: @pressure_imperial,
                              status: 'active',   
                              lat_long: params[:lat_long],  
			      created_at: DateTime.now
		    })

		if depression.save
			render :json => {status: "success", code: 200,  message: "Depression Inserted successfully.", meta: nil, data:nil}
		else
			render :json => {status: "failure", code: 422,  message: depression.errors, data: nil}
		end	
end

   def depression_update 
   
             @user_depression = DepressionWidget.where('id = ?',params[:id])
	     @user_depression.update_all(status: "Inactive")	

            data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:depression_date]).strftime("%Y-%m-%d"),params[:location_key]).first
     
            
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
              depression = DepressionWidget.new({
			      depression_level: params[:depression_level],		      
			      depression_date: params[:depression_date], 
			      depression_time: params[:depression_time], 
			      user_id: params[:user_id],		      
			      healthcoach_indicator: params[:healthcoach_indicator],
			      healthcoach_user_id: healthcoach_user_id,
			      location_key: params[:location_key],
			      location_city: @place, 
			      description: params[:description], 
			      widget_entry: params[:widget_entry],		  
			      weather_name:  @climate, 
                              max_temperature: @max_temp,
                              min_temperature: @min_temp, 
                              humidity: @humidity,
                              pressure_metric: @pressure_metric,
                              pressure_imperial: @pressure_imperial,   
                              status: 'active',    
                              lat_long: params[:lat_long],     
			      created_at: DateTime.now
		    })

		 if depression.save
			render :json => {status: "success", code: 200,  message: "Depression Inserted successfully.", meta: nil, data:nil}
		else
			render :json => {status: "failure", code: 422,  message: depression.errors, data: nil}
		end
	
 end


def depression_result_insert    
     
 data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:depression_date]).strftime("%Y-%m-%d"),params[:location_key]).first      
            
            if data             
               @climate= data.weather_category 
               @place=data.city
               @max_temp = data.max_temperature
               @min_temp = data.min_temperature
               @humidity=data.humidity
               @pressure_metric=data.pressure_metric
               @pressure_imperial=data.pressure_imperial 
            end   
      
	     healthcoach_user_id = nil
	     healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id  

              depresult = DepressionResult.new({
	      diagnostic_test_type: params[:diagnostic_test_type],
 	      score: params[:score],
              severity: params[:severity], 		      
	      depression_date: params[:depression_date], 
              depression_time: params[:depression_time], 
	      description: params[:description],
	      user_id: params[:user_id],		      
	      healthcoach_indicator: params[:healthcoach_indicator],              
              location_key: params[:location_key], 
              healthcoach_user_id: healthcoach_user_id,	      
              location_city: @place,              	       	  
              weather_name: @climate, 
              max_temperature: @max_temp,
              min_temperature: @min_temp,
              humidity: @humidity,
              pressure_metric: @pressure_metric,
              pressure_imperial: @pressure_imperial,
              lat_long: params[:lat_long],                 
	      created_at: DateTime.now
	     })

		if depresult.save
			#render :json => {status: "success", code: 200,  message: "Depression added successfully.", meta: nil, data:nil}
                        render :json => {status: "success", code: 200,  message: "Depression added successfully.", meta: nil, data: depresult.id}
		else
			render :json => {status: "failure", code: 422,  message: depresult.errors, data: nil}
		end	
end

def depression_answers_insert

         healthcoach_user_id = nil
         healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id  
         resid = params[:result_id]
              depanswer = DepressionAnswer.new({
              diagnostic_test_type: params[:diagnostic_test_type],
              user_id: params[:user_id],
              result_id: params[:result_id],
              depression_date: params[:depression_date],
              depression_time: params[:depression_time],
              question_id: params[:question_id],
              questions: params[:questions],
              answer: params[:answer],              
              healthcoach_indicator: params[:healthcoach_indicator],              
              healthcoach_user_id: healthcoach_user_id,          
              created_at: DateTime.now,
              updated_at: DateTime.now
         })                   

        if depanswer.save
                if (params[:resulttype] == '1')
                         depresdata = DepressionResult.where("id = ?", resid).first
                         depresults = DepressionAnswer.new({
                              results_score: depresdata.score,
                              results_severity: depresdata.severity,
                              user_id: depresdata.user_id,
                              result_id: resid,
                              diagnostic_test_type: depresdata.diagnostic_test_type+ " result",
                              depression_date: depresdata.depression_date,
                              depression_time: depresdata.depression_time,
                   healthcoach_indicator: depresdata.healthcoach_indicator,
                  healthcoach_user_id: healthcoach_user_id,    
                  created_at: DateTime.now,
                  updated_at: DateTime.now
                 })
                        depresults.save  
               end
                                                         
            render :json => {status: "success", code: 200,  message: "Depression added successfully.", meta: nil, data:nil}
        else
            render :json => {status: "failure", code: 422,  message: depanswer.errors, data: nil}
        end
end


def depression_list
         #key = 'VINOTH'
         message =  valid_pain_params(params[:start_date], params[:end_date])
        if message.blank?                   
            start_date = DateTime.strptime(params[:start_date], "%m/%d/%Y").beginning_of_day
            end_date = DateTime.strptime(params[:end_date], "%m/%d/%Y").end_of_day
            time_zone = current_user.time_zone
              #healthcoach_ind = "0"
              #healthcoach_ind  = User.where("Id = ?", current_user.id).first.healthcoach_indicator                    
                     data = DepressionWidget.select(:id,:depression_level,:depression_date,:depression_time, :description , :location_city, :weather_name, :max_temperature, :min_temperature, :created_at,:location_key).order("depression_date DESC,depression_time DESC").where(:user_id => current_user.id,:depression_date => start_date..end_date,:status => 'active').group_by{|j| j.depression_date.in_time_zone(time_zone).to_date}  
           if data.blank?
               render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        else            
               render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data:data}
       end
        else
         render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        end
 end
 
def depression_detailsbyid

        data =  DepressionWidget.where("id= ?",params[:id]).first
        if data.blank?            
             render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        else            
              data =  data.as_json(only:[:id, :depression_level,:depression_date,:depression_time,:description, :location_city, :weather_name, :created_at,:location_key])
              render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
        end
  end

      def depression_reportslist
         type = params[:reporttype]                                     
         end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
         start_date = end_date - type.to_i.days    
         start_date1= start_date.strftime("%Y-%m-%d")    
         end_date1= end_date.strftime("%Y-%m-%d")                
         data =  DepressionWidget.where("user_id= ? AND depression_date  BETWEEN ? AND ?  AND status= ?",current_user.id,start_date1,end_date1,'active').order("depression_date DESC,depression_time DESC")  
            if data.blank?            
                 render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
            else            
                  data =  data.as_json(only:[:id, :depression_level,:depression_date,:depression_time,:description, :location_city, :weather_name, :created_at,:location_key])
              render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
            end
      end

def depression_resultlist             
        data =  DepressionResult.where("user_id= ?",current_user.id).order("depression_date DESC,depression_time DESC")
        if data.blank?            
             render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        else        
              
              render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
        end
  end

 def share_depression_report
         type = params[:reporttype]
         email = params[:email]
         healthcoach_ind = params[:healthcoach_indicator]                                   
         end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
         start_date = end_date - type.to_i.days    
         start_date1= start_date.strftime("%Y-%m-%d")    
         end_date1= end_date.strftime("%Y-%m-%d") 
         uid = current_user.id
        SendNotification.email_depression_report(email,start_date1,end_date1,uid,healthcoach_ind)          
        render :json => {status: "success", code: 200,  message: "Report shared successfully", meta:nil, data: "Report shared successfully"}
  end


def share_depression_result_report
         #type = params[:reporttype]
         type = 30
         email = params[:email]
         healthcoach_ind = params[:healthcoach_indicator]                                   
     end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
     start_date = end_date - type.to_i.days    
         start_date1= start_date.strftime("%Y-%m-%d")    
         end_date1= end_date.strftime("%Y-%m-%d")  
         current_user_id = current_user.id    
     SendDepressionnotification.email_depression_result_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)          
        render :json => {status: "success", code: 200,  message: "Report shared successfully", meta:nil, data: "Report shared successfully"}
  end

  def  email_latitude
         current_user_id = current_user.id    
        SendDepressionnotification.email_latitude(params[:error_message],params[:error_subject],current_user_id)          
        render :json => {status: "success", code: 200,  message: "Please check your mail", meta:nil, data: "Please check your mail"}
  end

end