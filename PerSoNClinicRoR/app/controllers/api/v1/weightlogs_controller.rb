include Api::V1::WeightlogsHelper
class Api::V1::WeightlogsController < Api::V1::BaseController 

@climate= nil
@place=nil  
@max_temp = nil
@min_temp = nil  
@humidity=nil
@pressure_metric=nil
@pressure_imperial=nil
 

def weightlog_insert  
     
 data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:weight_entered_date]).strftime("%Y-%m-%d"),params[:location_key]).first           
         if data             
          @climate= data.weather_category 
          @place=data.city
          @max_temp = data.max_temperature
          @min_temp = data.min_temperature
          @humidity = data.humidity
          @pressure_metric=data.pressure_metric
          @pressure_imperial=data.pressure_imperial
         end   
	     healthcoach_user_id= nil
	     healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id   

              weightlog = WeightLog.new({
			      weight: params[:weight],		      
			      weight_entered_date: params[:weight_entered_date], 
			      weight_entered_time: params[:weight_entered_time], 
                              weight_measurement: params[:weight_measurement], 
			      user_id: params[:user_id],		      
			      healthcoach_indicator: params[:healthcoach_indicator],
			      healthcoach_user_id: healthcoach_user_id,
			      location_key: params[:location_key],
			      location_city: @place,
			      weather_name: @climate, 
                              status: 'active',  
                              max_temperature: @max_temp,  
                              min_temperature: @min_temp, 
			      humidity: @humidity,
			      pressure_metric: @pressure_metric,
                              pressure_imperial:@pressure_imperial,  
                              lat_long: params[:lat_long],   
			      created_at: DateTime.now
		    })

		if weightlog.save
			render :json => {status: "success", code: 200,  message: "Weight log Inserted successfully.", meta: nil, data:nil}
		else
			render :json => {status: "failure", code: 422,  message: weightlog.errors, data: nil}
		end	
end

   def weightlog_update 

 data = Weather.where("forecast_date = ? AND location_key = ?",DateTime.parse(params[:weight_entered_date]).strftime("%Y-%m-%d"),params[:location_key]).first
            
         if data             
          @climate= data.weather_category 
          @place=data.city
          @max_temp = data.max_temperature
          @min_temp = data.min_temperature
          @humidity = data.humidity
          @pressure_metric=data.pressure_metric
          @pressure_imperial=data.pressure_imperial
         end
   
               @weightlog = WeightLog.where('id = ?',params[:id])
	       @weightlog.update_all(status: "Inactive")
	      

             healthcoach_user_id= nil
	     healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id   

              weightlog = WeightLog.new({
			      weight: params[:weight],		      
			      weight_entered_date: params[:weight_entered_date], 
			      weight_entered_time: params[:weight_entered_time], 
                              weight_measurement: params[:weight_measurement], 
			      user_id: params[:user_id],		      
			      healthcoach_indicator: params[:healthcoach_indicator],
			      healthcoach_user_id: healthcoach_user_id,
			      location_key: params[:location_key],
			      location_city: @place,
			      weather_name: @climate, 
                              status: 'active',  
                              max_temperature: @max_temp,  
                              min_temperature: @min_temp, 
			      humidity: @humidity,
			      pressure_metric: @pressure_metric,
                              pressure_imperial:@pressure_imperial,  
                              lat_long: params[:lat_long],   
			      created_at: DateTime.now
		    })

		 if weightlog.save
			render :json => {status: "success", code: 200,  message: "Weight log  Updated successfully.", meta: nil, data:nil}
		else
			render :json => {status: "failure", code: 422,  message: weightlog.errors, data: nil}
		end
		 
	
end

  def weightlog_delete
       data = WeightLog.where('id = ?',params[:id]).first
         if data.blank?			 
	      render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
	      else
              data.destroy
              render :json => {status: "success", code: 200,  message: "Record deleted successfully", meta:nil, data: "Record deleted successfully"}
          end
  end
def weightlog_list           
         message =  valid_pain_params(params[:start_date], params[:end_date])
		if message.blank?                   
			start_date = DateTime.strptime(params[:start_date], "%m/%d/%Y").beginning_of_day
			end_date = DateTime.strptime(params[:end_date], "%m/%d/%Y").end_of_day
			time_zone = current_user.time_zone                        
		        healthcoach_ind  = User.where("Id = ?", current_user.id).first.healthcoach_indicator                    
                     data = WeightLog.select(:id,:weight,:weight_entered_date,:weight_entered_time,:weight_measurement, :location_city, :weather_name,:max_temperature, :min_temperature, :created_at,:location_key).order("weight_entered_date DESC,weight_entered_time DESC").where(:user_id => current_user.id, :weight_entered_date => start_date..end_date,:status => 'active').group_by{|j| j.weight_entered_date.in_time_zone(time_zone).to_date}  
           if data.blank? 
               render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
	    else            
               render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data:data}
	   end
        else
         render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
        end
 end
 
 
   def weightlog_reportslist
		 type = params[:reporttype]                                     
		 end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
		 start_date = end_date - type.to_i.days	
		 start_date1= start_date.strftime("%Y-%m-%d")	
		 end_date1= end_date.strftime("%Y-%m-%d")                  
		 data =  WeightLog.where("user_id= ? AND weight_entered_date  BETWEEN ? AND ?  AND status= ?",current_user.id,start_date1,end_date1,'active').order("weight_entered_date DESC,weight_entered_time DESC") 
			if data.blank?			 
				 render :json => {status: "Failure", code: 422,  message: "No Record found", meta:nil, data: "No record found"}
			else			
				  data =  data.as_json(only:[:id,:weight,:weight_entered_date,:weight_entered_time,:weight_measurement, :location_city, :weather_name, :created_at,:location_key])
		      render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
			end
	  end

  

 def share_weightlog_report
         type = params[:reporttype] 
         email = params[:email] 
         healthcoach_ind = params[:healthcoach_indicator]                                   
	 end_date = Time.now.in_time_zone(current_user.time_zone).to_date                 
	 start_date = end_date - type.to_i.days	
         start_date1= start_date.strftime("%Y-%m-%d")	
         end_date1= end_date.strftime("%Y-%m-%d")  
         current_user_id = current_user.id    
	 SendNotification.email_weightlog_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)          
		render :json => {status: "success", code: 200,  message: "Report shared successfully", meta:nil, data: "Report shared successfully"}
  end

  
  

end
