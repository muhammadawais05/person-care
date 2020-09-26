module ApplicationHelper
	def bootstrap_class_for flash_type
		case flash_type
		when :success, "success"
		  "alert-success"
		when :error, "error"
		  "alert-danger"
		when :alert, "alert"
		  "alert-warning"
		when :notice, "notice"
		  "alert-info"
		else
		  flash_type.to_s
		end
	end

	def responsetext
		@responsetext ||= YAML.load_file("#{Rails.root.to_s}/config/responsetext.yml")["responsetext"]
	end

  def textmessage
    @textmessage ||= YAML.load_file("#{Rails.root.to_s}/config/textmessage.yml")["textmessage"]
  end

  def appconfig
    @appconfig ||= YAML.load_file("#{Rails.root.to_s}/config/appsettings.yml")["#{Rails.env.to_s}"]
  end

	def sendmail_email
		appconfig["sendmail_email"]
	end

	def sendmail_password
		appconfig["sendmail_password"]
	end

  def gcm_api_key
    appconfig["gcm_api_key"]
  end

 def fcm_api_key
    appconfig["fcm_api_key"]
  end

	def is_integer?
    	/\A[-+]?\d+\z/ === self
  	end

  	def is_float?
    	self.to_f.to_s == self
  	end

  	def is_valid_date?
  		!(Date.strptime(self, '%m/%d/%Y') rescue nil).blank?
  	end

    def report_date_format(date)
      date.to_date.strftime('%d/%m/%y') unless date.blank?
    end

    def report_time_format(time)
      time.blank? ? nil : time.to_datetime.strftime("%T")
      
    end

  	# def insert_seed_data_in_drug_data(user_id, start_date, end_date, entries_count)
  	# 	i = 0

  	# 	goal_setting = GoalSetting.where(user_id: user_id).first
  	# 	start_date.to_date.upto(end_date.to_date) do |event_date|
  	# 		UserDrugData.create! user_id: user_id, event_date: event_date, consumption_count: entries_count[i], circle_id: goal_setting.circle_id, goal_setting_id: goal_setting.id
  	# 		(entries_count[i] - i).times do
  	# 			WidgetEntry.add_entry(user_id, goal_setting.circle_id, goal_setting.id, "smoke", event_date, 1, "Kolkata")
  	# 		end
  	# 		k = i
  	# 		i.times do
  	# 			k = k-1
  	# 			EditEntry.add_entry(user_id, goal_setting.circle_id, goal_setting.id, "smoke", event_date, entries_count[i] - k)
  				
  	# 		end

  	# 		i = i +1
  	# 	end
  	# end
end
