class MailNotifier < ActionMailer::Base
  default from: Rails.configuration.action_mailer.default_options[:from]
 require 'wicked_pdf'
  include HTTParty
 #require 'wkhtmltopdf-binary'
 #require 'render_anywhere'
  #def send_support_member_instraction(user, code)
  #	@user = user
  #  @code = code
  #  mail( :to => @user.email, :subject => 'Set your profile')
  #end
 def send_support_member_instraction(user,code)
  	@user = user
        @code = code
        subject =  User.find(@user.invited_by_id).name+" Patient has invited you to join PerSoN"
	#subject =  "SarahPatient has invited you to join PerSoN"
    mail( :to => @user.email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
   end

  def send_meeting_confirmation(user, meeting, token)
    @token = token
    @user = user
    @attendees = meeting.users.pluck(:email).collect { |mail| "mailto:#{mail}" }

    subject =  "Meeting Invite by " + meeting.scheduler.name

    ical = Icalendar::Calendar.new
    e = Icalendar::Event.new
    e.dtstart = Icalendar::Values::DateTime.new meeting.start_time
    e.dtend   = Icalendar::Values::DateTime.new meeting.end_time
    @organiser = "mailto:#{meeting.scheduler.email}"
    e.organizer = Icalendar::Values::CalAddress.new(@organiser, cn: "#{meeting.scheduler.name}")
    e.attendee  = @attendees
    e.summary = "Appointment scheduled from PerSonCare"
    ical.add_event(e)
    ical.append_custom_property('METHOD', 'REQUEST')
    mail.attachments['appointment_invitation.ics'] = { :mime_type => 'text/calendar', content: ical.to_ical }

    mail( to: @user.email, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def meeting_scheduled(meeting)
    @meeting = meeting
    @attendees = meeting.users.pluck(:email).collect { |mail| "mailto:#{mail}" }
    subject =  "Meeting scheduled with " + meeting.scheduler.name

    ical = Icalendar::Calendar.new
    e = Icalendar::Event.new
    e.dtstart = Icalendar::Values::DateTime.new meeting.start_time
    e.dtend   = Icalendar::Values::DateTime.new meeting.end_time
    @organiser = "mailto:#{meeting.scheduler.email}"
    e.organizer = Icalendar::Values::CalAddress.new(@organiser, cn: "#{meeting.scheduler.name}")
    e.summary = "Appointment scheduled from PerSonCare"
    e.attendee  = @attendees
    ical.add_event(e)
    ical.append_custom_property('METHOD', 'REQUEST')
    mail.attachments['appointment_invitation.ics'] = { :mime_type => 'text/calendar', content: ical.to_ical }

    mail( to: meeting.scheduler.email, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def meeting_updated(meeting)
    attendee_emails = meeting.users.pluck(:email)
    @attendees = attendee_emails.collect { |mail| "mailto:#{mail}" }
    @emails = attendee_emails.push(meeting.scheduler.email)

    @organiser = "mailto:#{meeting.scheduler.email}"
    @meeting = meeting
    subject =  "Meeting updated with " + meeting.scheduler.name

    ical = Icalendar::Calendar.new
    e = Icalendar::Event.new
    e.dtstart = Icalendar::Values::DateTime.new meeting.start_time
    e.dtend   = Icalendar::Values::DateTime.new meeting.end_time
    e.organizer = Icalendar::Values::CalAddress.new(@organiser, cn: "#{meeting.scheduler.name}")
    e.summary = "Appointment updated from PerSonCare"
    e.attendee  = @attendees
    ical.add_event(e)
    ical.append_custom_property('METHOD', 'REQUEST')
    mail.attachments['appointment_invitation.ics'] = { :mime_type => 'text/calendar', content: ical.to_ical }

    mail( to: @emails, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_meeting_details(meeting)
    @meeting = meeting
    @emails = meeting.users.pluck(:email).push(meeting.scheduler.email)
    subject =  "Meeting scheduled with " + meeting.scheduler.name + " has ended"

    mail( to: @emails, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
 end

  def send_account_status_details(user)
  	@user = user
  	mail( :to => @user.email, :subject => 'PerSoN Account status changed') do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_verification_code_to_user(email, code)
  	@code = code
  	mail( :to => email, :subject => 'PerSoN Registration code') do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_heathcoach_notification_to_user(email,id)
    @id = id
    @email = email
    mail( :to => email, :subject => 'PerSoN Request to Join as Health Coach User') do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_patient_attached_to_healthcoach(email, screen_name)
    @screen_name = screen_name
    subject = "Patient attached successfully"
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_patient_removed_notification(email, screen_name)
    @screen_name = screen_name
    subject = "Patient removed successfully"
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_hc_added_notification(email, old_hc_screen_name, new_hc_screen_name)
    @old_hc_screen_name = old_hc_screen_name
    @new_hc_screen_name = new_hc_screen_name
    subject = "Healthcoach added successfully"
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_get_started_info_email(is_licensed, license_type, first_name, last_name, email, resume)
    @is_licensed = is_licensed
    @license_type = license_type
    @first_name = first_name
    @last_name = last_name
    @email = email
    @resume = resume
    email = 'anas@personclinic.net'

    attachments[resume.original_filename] = resume.read

    subject = "New counselor information received!"
    mail( to: email, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_payment_success_to_user(email, pdf_url)
    resp = HTTParty.get(pdf_url)
    file = Tempfile.new
    file.binmode
    file.write(resp.body)
    file.flush
    attachments['invoice.pdf'] = File.read(file.path)

    subject = "Payment added successfully"
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_account_activation_to_user(email,id)
    @id = id
    @email = email
    @user = User.where("id = ?",id).first
    subject="Account activation for #{@user.screen_name} at PerSoN."
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_patient_account_activation_to_user(email, token)
    @token = token
    @email = email
    @user = User.find_by(invitation_token: token)
    subject="Account activation for #{@user.screen_name} at PerSoN."
    mail( to: email, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_account_activation_toes_user(email,id)
    @id = id
    @email = email
    @user = User.where("id = ?",id).first
    subject="Activación de cuenta para #{@user.screen_name} at PerSoN."
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_patient_account_activation_toes_user(email, token)
    @token = token
    @email = email
    @user = User.find_by(invitation_token: token)
    subject="Activación de cuenta para #{@user.screen_name} at PerSoN."
    mail( to: email, subject: subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
  end

  def send_account_activation_to_admin(email,id,password)
    @id = id
    @email = email
    @password = password
    @user = User.where("id = ?",id).first
    subject="Account activation for "+@user.screen_name+" at PerSoN."
    mail( :to => email, :subject => subject) do |format|
      format.html { render layout: 'mail_notifier' }
    end
   end

  def  send_email_to_health(email,id,user_id)
     @id = id
     @email = email
     @admin = User.where("id = ?",id).first
     @user = User.where("id = ?",user_id).first
     subject="You have been invited as health coach."
     content =" Hi " +@admin.screen_name+ " \n\n    " +@user.screen_name+ " has invited you as health coach." +"\n\n" + "Best regards \nPerSoN team "
       mail(:to=>@email,:subject=>subject) do |format|
         format.text { render :html =>  content +"\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
      end
    end

  def send_subscribe_mail patient, healthcoach, type
    subject = "You have been #{type}d"
    content = " Hi " +healthcoach.screen_name+ " \n\n    " +patient.screen_name + " has #{type}d you."+"\n\n" + "Best regards \nPerSoN team "
    mail(:to=>healthcoach.email,:subject=>subject) do |format|
      format.text { render :html =>  content +"\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
    end
  end

   def  send_email_to_disablehealth(id,user_id)
     @id = id
     @admin = User.where("id = ?",id).first
     @user = User.where("id = ?",user_id).first
     subject="You have been disabled as health coach."
     content =" Hi " +@admin.screen_name+ " \n\n    " +@user.screen_name+ " has disabled you as health coach."+"\n\n" + "Best regards \nPerSoN team "
       mail(:to=>@admin.email,:subject=>subject) do |format|
         format.text { render :html =>  content +"\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
      end
    end

   def send_email_superadmin(current_user_id)
     @curentuser = User.where("id = ?",current_user_id).first
     @superadmin = User.where("is_superadmin = ?",true).first
     to= @superadmin.email
     subject= "Helathcoach profile has been updated"
     content = " Hi " +@superadmin.screen_name+ " \n\n    "+@curentuser.screen_name + " has updated his/her profile."+"\n\n" + "Best regards \nPerSoN team "
      mail(:to=>to,:subject=>subject,:cc=> 'velmurugan@msitl.com') do |format|
         format.text { render :html =>  content +"\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
     end
 end


   def send_email_notification(toemail,current_user_id)
     to= toemail
     @user= User.where("email = ?",toemail).first
     @curentuser = User.where("id = ?",current_user_id).first
     subject= "Your profile has been updated"
     content = " Hi " +@user.screen_name+ " \n\n    " +@curentuser.screen_name + " has updated your profile."+"\n\n" + "Best regards \nPerSoN team "
      mail(:to=>to,:subject=>subject) do |format|
         format.text { render :html =>  content +"\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
     end
 end


 def emailnotification_forum(toemail,fromuser,topic)
      to= toemail
     subject= fromuser+" has commented on your PerSoN post"
     content = fromuser + " has commented on your post "+topic+"."
      mail(:to=>to,:subject=>subject) do |format|
         format.text { render :html =>  content +"\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
     end
 end

 def  emailnotification_wall(toemail,fromuser)
      to= toemail
     subject= fromuser+" has commented on your wall"
     content = fromuser + " has commented on your wall post."
      mail(:to=>to,:subject=>subject) do |format|
         format.text { render :html => content + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
      end
 end

  def email_user_reject(id)
    @user = User.where("id = ?",id).first
    @admin = User.where(:id => @user.healthcoach_user_id).first
    #to= @admin.email
    to=[Rails.configuration.report_receipients]
    subject= User.find(id).name+" Rejected the Invitation"
    mail(:to=>to,:subject=>subject) do |format|
      format.text { render :html => "User not willing to change as healthcoach, User rejected the inviation." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
    end
 end

 def email_latitude(error_message,error_subject,current_user_id)
    @user =  User.where("id= ?",current_user_id).first
    to= 'lead@personclinic.net'
    subject= User.find(current_user_id).name+error_subject
    mail(:to=>to,:subject=>subject) do |format|
      format.text { render :html => error_message  }
    end
 end


def email_pain_report_old(email,start_date1,end_date1,current_user_id,healthcoach_ind)
     @pains =  Pain.where("user_id= ? AND scheduling_date  BETWEEN ? AND ? AND status= ? AND healthcoach_indicator=?",current_user_id,start_date1,end_date1,'active',healthcoach_ind)
    to= email
    content_type = "multipart/alternative"
    xlsx = render_to_string handlers: [:axlsx], template: "reports/downloadpain.xlsx.axlsx"
    filename = "PerSoN Pain Report-" + Time.now.utc.strftime("%Y-%m-%d-%H-%M UTC") + ".xlsx"
    #attachments["report.xlsx"] = {mime_type: Mime::XLSX, content: xlsx}
    attachments[filename] = {mime_type: Mime::XLSX, content: xlsx}
    subject="PerSoN User Pain Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
    mail(:to=>to,:subject=>subject) do |format|
      format.text { render :html => "The PerSoN  Pain Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@ersonclinic.net in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
   end
end

def email_weightlog_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)

 @weight =  WeightLog.where("user_id= ? AND weight_entered_date  BETWEEN ? AND ? AND status= ?",current_user_id,start_date1,end_date1,'active').order("weight_entered_date DESC,weight_entered_time DESC")
 @user =  User.where("id= ?",current_user_id).first

    ac = ActionController::Base.new()
    header_html = ac.render_to_string( partial: 'weight_log/header.pdf.erb', locals:  { report_title: 'Weightlog_Report', user: @user } )
    body_html   = ac.render_to_string( partial: "weight_log/show.pdf.erb", locals:  { weight: @weight}) #,:javascript_delay => 5000
    footer_html = ac.render_to_string( partial: 'weight_log/footer.pdf.erb' )

    @pdf = WickedPdf.new.pdf_from_string(
           body_html,
           orientation: 'Portrait',
           margin: { bottom: 10, top: 20 },
           header: { content: header_html }, footer: { content: footer_html } )

  # Attach to email as attachment.
  attachments["Weightlog_Report.pdf"] = @pdf

  # Send email. Attachment assigned above will automatically be included.
   subject= User.find(@user.id).name+ " PerSoN Weight log Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
   mail(:to=>email,:subject=>subject) do |format|
      format.text { render :html => User.find(@user.id).name + " Weight log Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@ersonclinic.net in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
   end
end


def email_pain_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)

 @pains =  Pain.where("user_id= ? AND scheduling_date  BETWEEN ? AND ? AND status= ?",current_user_id,start_date1,end_date1,'active').order("scheduling_date DESC,scheduling_time DESC")
 @user =  User.where("id= ?",current_user_id).first
 @daypains =  Pain.where("user_id= ?  AND   status = ? AND to_char(DATE(scheduling_date), 'YYYY-MM-DD')  BETWEEN ? AND ?",current_user_id,'active',start_date1,end_date1).order("scheduling_date DESC,scheduling_time DESC")
 @day_pains =  Pain.where("user_id= ? AND  status = ? AND to_char(DATE(scheduling_date), 'YYYY-MM-DD')  BETWEEN ? AND ?",current_user_id,'active',start_date1,end_date1).order("location ASC")
    ac = ActionController::Base.new()
    header_html = ac.render_to_string( partial: 'reports/header.pdf.erb', locals:  { report_title: 'Pain_Report', user: @user } )
    body_html   = ac.render_to_string( partial: "pains/show.pdf.erb", locals: {daypains: @daypains,
day_pains: @day_pains}) #,:javascript_delay => 5000
    footer_html = ac.render_to_string( partial: 'reports/footer.pdf.erb' )

    @pdf = WickedPdf.new.pdf_from_string(
           body_html,
           orientation: 'Portrait',
           margin: { bottom: 7, top: 10 },
           header: { content: header_html }, footer: { content: footer_html } )

  # Attach to email as attachment.
  attachments["Pains_Report.pdf"] = @pdf

  # Send email. Attachment assigned above will automatically be included.
   subject= User.find(@user.id).name+ " PerSoN Pain Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
   mail(:to=>email,:subject=>subject) do |format|
      format.text { render :html => User.find(@user.id).name + " Pain Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@ersonclinic.net in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
   end
end

def email_depression_report_old(email,start_date1,end_date1,uid,healthcoach_ind)
       @depressions =  DepressionWidget.where("user_id= ? AND depression_date  BETWEEN ? AND ?  AND status= ? AND healthcoach_indicator=?",uid,start_date1,end_date1,'active',healthcoach_ind)
    to= email
    content_type = "multipart/alternative"
    xlsx = render_to_string handlers: [:axlsx], template: "reports/downloaddepression.xlsx.axlsx"
    filename = "PerSoN Depression Report-" + Time.now.utc.strftime("%Y-%m-%d-%H-%M UTC") + ".xlsx"
    attachments[filename] = {mime_type: Mime::XLSX, content: xlsx}
    subject="PerSoN user Depression Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
    mail(:to=>to,:subject=>subject) do |format|
      format.text { render :html => "The PerSoN Depression Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@ersonclinic.net in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
   end
end




def email_depression_report(email,start_date1,end_date1,uid,healthcoach_ind)
      @depressions =  DepressionWidget.where("user_id= ? AND depression_date  BETWEEN ? AND ?  AND status= ?",uid,start_date1,end_date1,'active').order("depression_date DESC,depression_time DESC")
      @user =  User.where("id= ?",uid).first
      @daydepressions =  DepressionWidget.where("user_id= ?  AND to_char(DATE(depression_date), 'YYYY-MM-DD')  BETWEEN ? AND ?",uid,start_date1,end_date1).order("depression_date ASC,depression_time ASC")
      @day_depresults =  DepressionResult.where("user_id= ?  AND to_char(DATE(depression_date), 'YYYY-MM-DD')  BETWEEN ? AND ?",uid,start_date1,end_date1).order("severity ASC")
      @daydepresults =   DepressionResult.where("user_id= ?  AND to_char(DATE(depression_date), 'YYYY-MM-DD')  BETWEEN ? AND ?",uid,start_date1,end_date1).order("depression_date DESC,depression_time DESC")

    ac = ActionController::Base.new()
    header_html = ac.render_to_string( partial: 'pains/header.pdf.erb', locals:  { report_title: 'Mood_Report', user: @user } )
    body_html   = ac.render_to_string( partial: 'reports/show.pdf.erb', locals: {depressions: @depressions} )
    footer_html = ac.render_to_string( partial: 'pains/footer.pdf.erb' )

    @pdfs = WickedPdf.new.pdf_from_string(
           body_html,
           orientation: 'Landscape',
           margin: { bottom: 10, top: 20 },
           header: { content: header_html },
           footer: { content: footer_html } )

   attachments["Mood_Report.pdf"] = @pdfs
   subject= User.find(@user.id).name+ " PerSoN Mood Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
   mail(:to=>email,:subject=>subject) do |format|
      format.text { render :html => User.find(@user.id).name+  " Mood Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@personclinic.net in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
   end
end




def email_depression_result_report(email,start_date1,end_date1,current_user_id,healthcoach_ind)
    @user =  User.where("id= ?",current_user_id).first
    @depresdata = DepressionResult.where("user_id= ? AND depression_date  BETWEEN ? AND ? ",current_user_id,start_date1,end_date1)

    header_html = render_to_string( partial: 'depression/header.pdf.erb', locals:  { report_title: 'Depression Result Export', user: @user })
    body_html   = render_to_string( partial: "depression/show.pdf.erb", locals: {depresdata: @depresdata} )
    footer_html = render_to_string( partial: 'depression/footer.pdf.erb' )

    @pdf = WickedPdf.new.pdf_from_string(
           body_html,
           orientation: 'Portrait',
           margin: { bottom: 7, top: 10 },
           header: { content: header_html },
           footer: { content: footer_html } )

  # Attach to email as attachment.
   attachments["Depression_Result_Report.pdf"] = @pdf
   subject= User.find(@user.id).name+ " PerSoN Depression Result Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
   mail(:to=>email,:subject=>subject) do |format|
      format.text { render :html => User.find(@user.id).name+  " Depression Result Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@stage.person-clinic.com in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
   end


end


  def email_excel_report
      @users = User.where(:is_admin => false)
      @goal_settings = GoalSetting.all
      @user_drug_datas = UserDrugData.all.order("event_date DESC")
      widget_entries = WidgetEntry.where("event_date IS NOT NULL").order("created_at DESC").select("widget_entries.user_id AS user_id, widget_entries.event_date AS event_date, widget_entries.activity AS activity, widget_entries.entry_count AS entry_count, widget_entries.location AS location, 'Widget' AS entry_table, widget_entries.created_at AS created_at, widget_entries.consumption_count AS consumption_count")
      edit_entries = EditEntry.where("event_date IS NOT NULL").order("created_at DESC").select("edit_entries.user_id AS user_id, edit_entries.event_date AS event_date, edit_entries.activity AS activity, edit_entries.entry_count AS entry_count, edit_entries.location AS location, 'Edit' AS entry_table, edit_entries.created_at AS created_at, edit_entries.consumption_count AS consumption_count")
      sms_entries = SmsEntry.where("event_date IS NOT NULL").order("created_at DESC").select("sms_entries.user_id AS user_id, sms_entries.event_date AS event_date, sms_entries.activity AS activity, sms_entries.entry_count AS entry_count, '' AS location, 'SMS' AS entry_table, sms_entries.created_at AS created_at, sms_entries.consumption_count AS consumption_count")
      @entries = widget_entries + edit_entries + sms_entries
      @libraries = LibraryReport.all.order("created_at DESC")
      @weightlogs = WeightLog.where(:status => 'active').order("created_at DESC")
      @journals = JournalReport.all.order("created_at DESC")
      @walls = UserActivity.where(module_name: "Wall").order("updated_at DESC")
      @progress_report = UserActivity.where(module_name: ["Save Money Jar", "Edit Week Data", "Patient Progress Report"]).order("created_at DESC")
      @user_activities = UserActivity.all.order("created_at DESC")
      #@pains = Pain.where(:status => 'active').order("created_at DESC")
      @pains =  Pain.joins("LEFT JOIN  painsymptom_answers on  pains.id = painsymptom_answers.pains_id
      LEFT JOIN painsymptom_questions on painsymptom_answers.painsymptom_question_id = painsymptom_questions.id
      LEFT JOIN  pains_symptoms on  pains_symptoms.id = painsymptom_answers.painsymptom_id"
      ).select("pains_symptoms.symptoms, painsymptom_answers.id, painsymptom_answers.painsymptom_question_id, painsymptom_answers.pains_id,
      painsymptom_answers.answer,painsymptom_answers.other_symptoms, painsymptom_answers.painsymptom_id,painsymptom_questions.question,
      painsymptom_questions.question_type,painsymptom_questions.symptom_term,
      pains.scheduling_date,pains.scheduling_time,pains.pain_type,pains.location,pains.description,pains.city,pains.climate_name,pains.user_id,
      pains.min_temperature,pains.max_temperature,pains.lat_long,pains.pressure_imperial,pains.humidity").where("pains.status = 'active'").order("scheduling_date DESC,scheduling_time DESC")

      @depressions = DepressionWidget.where(:status => 'active').order("created_at DESC")
      #@depression_answers = DepressionAnswer.all.order("created_at DESC")
      @depression_answers = DepressionAnswer.joins("INNER JOIN depression_results on depression_results.id=depression_answers.result_id
                                              LEFT  JOIN depression_answer_types on depression_answer_types.answer_id=depression_answers.answer").select("depression_answers.*,depression_results.location_city,depression_results.weather_name,depression_results.max_temperature,depression_results.min_temperature,depression_results.lat_long,depression_results.pressure_imperial,depression_results.humidity,depression_answer_types.answer_text").order("created_at ASC")

      end_dates = Time.now.in_time_zone(current_user.time_zone).to_date
     start_dates = end_dates - 360.days
      @audits= Audit.joins("INNER JOIN  users  on  audits.user_id =users.id").select("audits.*,users.first_name,users.last_name")
.where("audits.healthcoach_user_id = ? AND to_char(DATE(audits.created_at), 'YYYY-MM-DD') BETWEEN ? AND ? ", current_user.id,start_dates,end_dates).order('audits.created_at DESC')


    to=[Rails.configuration.report_receipients]
    content_type = "multipart/alternative"
    xlsx = render_to_string handlers: [:axlsx], template: "reports/download.xlsx.axlsx"
    filename = "PerSoN Report-" + Time.now.utc.strftime("%Y-%m-%d-%H-%M UTC") + ".xlsx"
    #attachments["report.xlsx"] = {mime_type: Mime::XLSX, content: xlsx}
    attachments[filename] = {mime_type: Mime::XLSX, content: xlsx}
    subject="PerSoN Excel Report for " + Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC")
    mail(:to=>to,:subject=>subject) do |format|
      format.text { render :html => "The PerSoN User Report for " +  Time.now.utc.strftime("%Y-%m-%d-%H:%M UTC") + " is attached." + "\n\n" + "Please contact the application maintainer noreply@stage.person-clinic.com in case of questions." + "\n\n" + "Please DO NOT reply to this email since it is not a monitored email account." }
    end

  end
end
