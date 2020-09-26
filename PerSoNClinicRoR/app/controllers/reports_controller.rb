class ReportsController < ApplicationController
	use_growlyflash
	before_action :find_user, except: [:index]
        #@users = User.where("is_admin = ?", 'false')
	def index
		#@members = User.where(:is_admin => false).order('screen_name asc')
                # @members = User.where(:is_admin => false,:healthcoach_user_id => current_user.id,:healthcoach_indicator => 1).order('screen_name asc')
              @users = User.where("is_admin = ?", 'false')
                if current_user.is_superadmin == true
                  @members = User.where("is_admin = ?", 'false').order('screen_name asc')
                else
                  @members = User.where("is_admin = ? AND  healthcoach_user_id = ?  and healthcoach_indicator = ?", 'false', current_user.id,1).order('screen_name asc')
                end
                 # @members = User.where(:is_admin => false,:healthcoach_user_id => current_user.id).order('screen_name asc')
               session[:user_id] =  nil
               cookies[:module_name] = "report" 
               cookies[:start_time] = nil
               cookies[:location] = nil
	end

	def goal
            if current_user.is_superadmin == false 
		@users = User.where("is_admin = ?", 'false')
		@goal_setting = @user.goal_setting
		unless @goal_setting.blank?
			@weekly_report = UserDrugData.weekly_report(@goal_setting, nil, true)
			@monthly_report = UserDrugData.monthly_report(@goal_setting, nil)
		end
                @auditinsert = audit_user('goal',@user.id,'monitor')
            end
           if current_user.is_superadmin == true 
          audit();
           end

	end

       def audit_user(location,userid,actions)
              if (session[:user_id] != nil and current_user.id != 1) then
                         start_time = Time.parse(cookies[:start_time])
                         total_seconds = Time.now - start_time
                         minutes = (total_seconds % 3600 ).to_i
		         @audit_insert = Audit.new( user_id: session[:user_id],module_name:  cookies[:module_name], start_time:  cookies[:start_time],end_time: Time.now,location:  cookies[:location],created_at: Time.now,updated_at: Time.now,parent_start_time: Time.now,healthcoach_user_id: current_user.id,spent_minutes: minutes,actions: actions)
		         @audit_insert.save() 
                         cookies[:start_time] = Time.now
			 session[:user_id] = userid
                         cookies[:location] = location
                 else
			 cookies[:start_time] = Time.now
			 session[:user_id] = userid
                         cookies[:location] = location
                 end
               return 'success'
        end

        def audit_old
                end_dates = Time.now.in_time_zone(current_user.time_zone).to_date
		start_dates = end_dates - 10.days
              @audit_mem = Audit.where("user_id = ? AND to_char(DATE(created_at), 'YYYY-MM-DD')  BETWEEN ? AND ? ", @user.id ,start_dates,end_dates).order('created_at DESC')

        end
         
       def audit
              end_dates = Time.now.in_time_zone(current_user.time_zone).to_date
              start_dates = end_dates - 10.days
              session[:user_id]=@user.id
               if current_user.is_superadmin == true              
                     @audit_mem = Audit.joins("INNER JOIN  users  on  audits.healthcoach_user_id =users.id").select("audits.*,users.first_name,users.last_name")
.where("user_id= ? AND to_char(DATE(audits.created_at), 'YYYY-MM-DD') BETWEEN ? AND ? ", @user.id, start_dates,end_dates).order('audits.created_at DESC')
               else
  @audit_mem = Audit.joins("INNER JOIN  users  on  audits.healthcoach_user_id =users.id").select("audits.*,users.first_name,users.last_name")
.where("user_id= ?  AND to_char(DATE(audits.created_at), 'YYYY-MM-DD') BETWEEN ? AND ? ", @user.id,start_dates,end_dates).order('audits.created_at DESC')
                end
       end  

        def therapists_old
		@user = User.where(id: params[:id]).first
		@therapist = Therapist.where(:user_id => @user.id).order("created_at DESC")
                @auditinsert = audit_user('therapists',@user.id,'monitor')
	
	end

         def therapists
                @therapist = Therapist.joins("INNER JOIN  users  on  therapists.parent_id = users.id").select("therapists.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC")
                @auditinsert = audit_user('therapists',@user.id,'monitor')
    
         end


        def createtherapist
           unless params[:therapist][:content].blank?
             @user = User.where(id: params[:id]).first
              @theraphy_insert = Therapist.new( parent_id: current_user.id, user_id:  @user.id,content: params[:therapist][:content],
						location: '',created_at: Time.now,  updated_at: Time.now )
                   if @theraphy_insert.save
                      @auditinsert = audit_user('create_therpists',@user.id,'actions')
                      #@message = "Therapy posted successfully"+ " &nbsp;"
		      flash[:success] = "Therapy posted successfully" + " &nbsp;"
                   else
                      @auditinsert = audit_user('create_therpists',@user.id,'actions')
                      #@message = "Therapy posted failure"+ " &nbsp;"
		      flash[:success] = "Therapy posted failure" + " &nbsp;"
                   end
                  @therapist = Therapist.joins("INNER JOIN  users  on  therapists.parent_id = users.id").select("therapists.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC")
              end
                 respond_to do |format|               
		    format.js
		  end  
        end

	def module
		
	end

	def daily_usage
		@daily_usages = UserDrugData.where(user_id: @user.id).order("event_date DESC")
		@goal_setting = @user.goal_setting
                 @auditinsert = audit_user('daily_usage',@user.id,'monitor')
	end

	def cig_counter_data
		@widget_entries = WidgetEntry.where(user_id: @user.id).order("created_at DESC")
                @auditinsert = audit_user('cgi_counter_data',@user.id,'monitor')
	end

	def wall
                #user = User.where(id: @user.id).first
		#if @user.is_admin?
		#@walls = Wall.where("wall_user_id", @user.healthcoach_user_id)
		#else
		@walls = Wall.where(from_user_id: @user.id).order("updated_at DESC")
                #end
                @auditinsert = audit_user('wall',@user.id,'monitor')
	end

	def journal
               
		@journals = Journal.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id,:healthcoach_indicator => 1).order("created_at DESC")
                 @auditinsert = audit_user('journal',@user.id,'monitor')
	end
         
        def pains
		@pains = Pain.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id,:status => 'active',:healthcoach_indicator => 1).order("scheduling_date DESC,scheduling_time DESC")
                 @auditinsert = audit_user('pains',@user.id,'monitor')
	end
        
       def depressions
           @depressions = DepressionWidget.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id,:status => 'active',:healthcoach_indicator => 1).order("created_at DESC") 
            @auditinsert = audit_user('depressions',@user.id,'monitor')         

        end

        def weight_logs
          @weightlogs = WeightLog.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id,:healthcoach_indicator => 1).order("created_at DESC")
           @auditinsert = audit_user('weight',@user.id,'monitor')
          
        end

	def download
                   end_dates = Time.now.in_time_zone(current_user.time_zone).to_date
                   start_dates = end_dates - 360.days
		if params[:download_type] == "all_users"
			#@users = User.where(:is_admin => false)
                        if current_user.is_superadmin == true
                          @users = User.where("is_admin = ?", 'false')
                        else
                          @users = User.where("is_admin = ? AND  healthcoach_user_id = ?  and healthcoach_indicator = ?", 'false', current_user.id,1)
                        end
			@goal_settings = GoalSetting.all
			@user_drug_datas = UserDrugData.all.order("event_date DESC")
			widget_entries = WidgetEntry.where("event_date IS NOT NULL").order("created_at DESC").select("widget_entries.user_id AS user_id, widget_entries.event_date AS event_date, widget_entries.activity AS activity, widget_entries.entry_count AS entry_count, widget_entries.location AS location, 'Widget' AS entry_table, widget_entries.created_at AS created_at, widget_entries.consumption_count AS consumption_count")
			edit_entries = EditEntry.where("event_date IS NOT NULL").order("created_at DESC").select("edit_entries.user_id AS user_id, edit_entries.event_date AS event_date, edit_entries.activity AS activity, edit_entries.entry_count AS entry_count, edit_entries.location AS location, 'Edit' AS entry_table, edit_entries.created_at AS created_at, edit_entries.consumption_count AS consumption_count")
			sms_entries = SmsEntry.where("event_date IS NOT NULL").order("created_at DESC").select("sms_entries.user_id AS user_id, sms_entries.event_date AS event_date, sms_entries.activity AS activity, sms_entries.entry_count AS entry_count, '' AS location, 'SMS' AS entry_table, sms_entries.created_at AS created_at, sms_entries.consumption_count AS consumption_count")
			@entries = widget_entries + edit_entries + sms_entries
			@libraries = LibraryReport.all.order("created_at DESC")

			@journals = JournalReport.all.order("created_at DESC")
			@walls = UserActivity.where(module_name: "Wall").order("updated_at DESC")
			@progress_report = UserActivity.where(module_name: ["Save Money Jar", "Edit Week Data", "Patient Progress Report"]).order("created_at DESC")
			@user_activities = UserActivity.all.order("created_at DESC")
                        #@pains = Pain.where(:healthcoach_user_id => current_user.id,:status => 'active',:healthcoach_indicator => 1).order("scheduling_date DESC,scheduling_time DESC")
                        @weightlogs = WeightLog.where(:status => 'active',:healthcoach_user_id => current_user.id,:healthcoach_indicator => 1).order("created_at DESC")
@pains =  Pain.joins("LEFT JOIN  painsymptom_answers on  pains.id = painsymptom_answers.pains_id
LEFT JOIN painsymptom_questions on painsymptom_answers.painsymptom_question_id = painsymptom_questions.id 
 LEFT JOIN  pains_symptoms on  pains_symptoms.id = painsymptom_answers.painsymptom_id"
).select("pains_symptoms.symptoms, painsymptom_answers.id, painsymptom_answers.painsymptom_question_id, painsymptom_answers.pains_id,
 painsymptom_answers.answer,painsymptom_answers.other_symptoms, painsymptom_answers.painsymptom_id,painsymptom_questions.question,
painsymptom_questions.question_type,painsymptom_questions.symptom_term,
pains.scheduling_date,pains.scheduling_time,pains.pain_type,pains.location,pains.description,pains.city,pains.climate_name,pains.user_id,
pains.min_temperature,pains.max_temperature,pains.lat_long,pains.pressure_imperial,pains.humidity").where("pains.healthcoach_user_id = ? And pains.status = ? 
and pains.healthcoach_indicator = ?",current_user.id,'active',1).order("scheduling_date DESC,scheduling_time DESC")

                        @depressions = DepressionWidget.where(healthcoach_user_id: current_user.id,:status => 'active',:healthcoach_indicator => 1).order("created_at DESC")
                        @depression_answers  = DepressionAnswer.joins("INNER JOIN depression_results on depression_results.id=depression_answers.result_id
                                              LEFT  JOIN depression_answer_types on depression_answer_types.answer_id=depression_answers.answer").select("depression_answers.*,
   depression_results.location_city,depression_results.weather_name,depression_results.max_temperature,depression_results.lat_long, depression_results.min_temperature,depression_results.pressure_imperial,depression_results.humidity, depression_answer_types.answer_text").where(:healthcoach_user_id => current_user.id,:healthcoach_indicator => 1).order("created_at ASC")   
		
                       @audits= Audit.joins("INNER JOIN  users  on  audits.user_id =users.id").select("audits.*,users.first_name,users.last_name")
.where("audits.healthcoach_user_id = ? AND to_char(DATE(audits.created_at), 'YYYY-MM-DD') BETWEEN ? AND ? ", current_user.id,start_dates,end_dates).order('audits.created_at DESC') 

             else
			if( params[:download_type] == "current_users")
                              user_ids = session[:user_id]
                        else
                              user_ids = params[:specific_user_names].split(",")
                        end
			@users = User.where(is_admin: false, id: user_ids)
			@goal_settings = GoalSetting.where(user_id: user_ids)
			@user_drug_datas = UserDrugData.where(user_id: user_ids).order("event_date DESC")
			widget_entries = WidgetEntry.where(user_id: user_ids).order("created_at DESC").select("widget_entries.user_id AS user_id, widget_entries.event_date AS event_date, widget_entries.activity AS activity, widget_entries.entry_count AS entry_count, widget_entries.location AS location, 'Widget' AS entry_table, widget_entries.created_at AS created_at, widget_entries.consumption_count AS consumption_count")
			edit_entries = EditEntry.where(user_id: user_ids).order("created_at DESC").select("edit_entries.user_id AS user_id, edit_entries.event_date AS event_date, edit_entries.activity AS activity, edit_entries.entry_count AS entry_count, edit_entries.location AS location, 'Edit' AS entry_table, edit_entries.created_at AS created_at, edit_entries.consumption_count AS consumption_count")
			sms_entries = SmsEntry.where(user_id: user_ids).order("created_at DESC").select("sms_entries.user_id AS user_id, sms_entries.event_date AS event_date, sms_entries.activity AS activity, sms_entries.entry_count AS entry_count, '' AS location, 'SMS' AS entry_table, sms_entries.created_at AS created_at, sms_entries.consumption_count AS consumption_count")
			@entries = widget_entries + edit_entries + sms_entries
			@walls = UserActivity.where(module_name: "Wall", user_id: user_ids).order("updated_at DESC")
			@journals = JournalReport.where(user_id: user_ids).order("created_at DESC")
			@libraries = LibraryReport.where(user_id: user_ids).order("created_at DESC")
			@progress_report = UserActivity.where(user_id: user_ids, module_name: ["Progress Report", "Save Money Jar", "Edit Week Data", "Patient Progress Report"]).order("created_at DESC")
			@user_activities = UserActivity.where(user_id: user_ids).order("created_at DESC")
                        #@pains = Pain.where(user_id: user_ids,healthcoach_user_id: current_user.id, status: 'active',healthcoach_indicator: 1).order("scheduling_date DESC,scheduling_time DESC")
                        @weightlogs = WeightLog.where(status: 'active',user_id: user_ids, healthcoach_user_id: current_user.id, healthcoach_indicator: 1).order("created_at DESC")
                       @pains =  Pain.joins("LEFT JOIN  painsymptom_answers on  pains.id = painsymptom_answers.pains_id
LEFT JOIN painsymptom_questions on painsymptom_answers.painsymptom_question_id = painsymptom_questions.id 
 LEFT JOIN  pains_symptoms on  pains_symptoms.id = painsymptom_answers.painsymptom_id"
).select("pains_symptoms.symptoms, painsymptom_answers.id, painsymptom_answers.painsymptom_question_id, painsymptom_answers.pains_id, 
painsymptom_answers.answer,painsymptom_answers.other_symptoms, painsymptom_answers.painsymptom_id,painsymptom_questions.question,
painsymptom_questions.question_type,painsymptom_questions.symptom_term,
pains.scheduling_date,pains.scheduling_time,pains.pain_type,pains.location,pains.description,pains.city,pains.climate_name,pains.user_id,
pains.min_temperature,pains.max_temperature,pains.lat_long,pains.pressure_imperial,pains.humidity").where("pains.user_id in (?) and pains.healthcoach_user_id = ? And pains.status = ? 
and pains.healthcoach_indicator = ?",user_ids,current_user.id,'active',1).order("scheduling_date DESC,scheduling_time DESC")

@depressions = DepressionWidget.where(user_id: user_ids,healthcoach_user_id: current_user.id, status: 'active',healthcoach_indicator: 1).order("created_at DESC")
                       @depression_answers  = DepressionAnswer.joins("INNER JOIN depression_results on depression_results.id=depression_answers.result_id
                                              LEFT  JOIN depression_answer_types on depression_answer_types.answer_id=depression_answers.answer").select("depression_answers.*,
   depression_results.location_city,depression_results.weather_name,depression_results.max_temperature,depression_results.lat_long,depression_results.min_temperature, depression_results.pressure_imperial,depression_results.humidity,depression_answer_types.answer_text").where(:healthcoach_user_id => current_user.id ,:healthcoach_indicator => 1,:user_id => user_ids).order("created_at ASC")
		     
                       @audits= Audit.joins("INNER JOIN  users  on  audits.user_id =users.id").select("audits.*,users.first_name,users.last_name")
.where("user_id in (?) AND audits.healthcoach_user_id = ? AND to_char(DATE(audits.created_at), 'YYYY-MM-DD') BETWEEN ? AND ? ", user_ids,current_user.id,start_dates,end_dates).order('audits.created_at DESC') 

                    end
	 	respond_to do |format| 
			format.xlsx {render xlsx: 'download',filename: "download.xlsx"}
    	end
		
	end



	private
		def find_user
			@user = User.where(id: params[:id]).first
		end

end
