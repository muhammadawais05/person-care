class UsersController < ApplicationController
  require 'bcrypt'
  skip_before_action :authenticate_user!, only: [:set_profile, :edit_profile, :update_profile, :show_profile, :set_healthcoach, :set_activationadmin,
:set_accountactivation,:userdetails_get,:userdetails_insert, :account_activation, :update_password]
  skip_before_action :check_admin_user, only: [:set_profile, :edit_profile, :update_profile, :show_profile, :set_healthcoach,
:set_activationadmin, :set_accountactivation,:userdetails_get,:userdetails_insert, :account_activation, :update_password]

  before_action :setup_meeting_details, only: :meetings_details

  def index
    cond = (" is_admin = false")
    cond += " and ( healthcoach_user_id = #{current_user.id} OR  healthcoach_user_id = 0 )" if current_user.is_superadmin == false
    cond += " and CASE WHEN users.screen_name is null THEN email ELSE screen_name END ilike '%#{params[:search]}%'" if params[:search].present?
    @members = User.get_users_with_pagination current_user, params[:page], cond, User::PER_PAGE, true, params[:basic_info]
    session[:user_id] =  nil
    cookies[:module_name] = "user"
    cookies[:start_time] = nil
    cookies[:location] = nil
    respond_to do |format|
      format.js
      format.html
    end
  end

      def show
               unless  (cookies[:start_time].blank?  and current_user.id = 1) then
                         start_time = Time.parse(cookies[:start_time])
                         total_seconds = Time.now - start_time
                         minutes = (total_seconds % 3600 ).to_i
             @audit_insert = Audit.new( user_id: session[:user_id],module_name:  cookies[:module_name],
start_time:  cookies[:start_time],end_time: Time.now,location:  cookies[:location],created_at: Time.now,updated_at: Time.now,parent_start_time: Time.now,
healthcoach_user_id: current_user.id,spent_minutes: minutes,actions: 'monitor')
             @audit_insert.save()
                        session[:user_id] =  nil
                       cookies[:start_time] = nil
                        cookies[:location] = nil
                 end
     respond_to do |format|
      format.html
    end

        end

       def createadmin
                puts 'user already exisits'
                @user_row = User.where("email = ?", params[:user][:email])
                puts 'user already exisits'
                unless @user_row.blank?
                       puts 'user already exisits'
                        flash[:failure] = "User already exisits" + " &nbsp;"
      #User.create! :screen_name => params[:user][:screen_name], :first_name => params[:user][:first_name], :last_name => params[:user][:last_name], :email=>params[:user][:email], :password => params[:user][:password], :password_confirmation => params[:user][:password_confirmation], :is_admin => true, :account_status_id => AccountStatus.active_id
                       redirect_to new_admin_path
                 else
                    # @user_insert = User.new(screen_name: params[:user][:screen_name], first_name: params[:user][:first_name], last_name: params[:user][:last_name],
                    # email: params[:user][:email], password: params[:user][:password], password_confirmation: params[:user][:password_confirmation], is_admin: true,
                     #  account_status_id: AccountStatus.active_id)
                    # @user_insert.save();
                    puts 'user not exisits'
                    flash[:success] = "Your Session"
                    redirect_to new_user_invitation_path
                end
               #respond_to do |format|
      #format.html
    #end
      #super()
  end

  def basic_info
    @user = User.where(id: params[:id]).first

    if params[:type].to_s == "unsubscribe"
      walls = Wall.where("from_user_id NOT IN (?) and from_user_id = ? and healthcoach_user_id = ?", User.where(is_admin: true).pluck(:id), params[:id], current_user.id)

      if @user.update(healthcoach_user_id: 0, healthcoach_indicator: 0)
        walls.update_all(healthcoach_indicator: 0)
      end
    end
    @circle = @user.user_circle_roles.first.circle

    respond_to do |format|
      format.js
    end

    @auditinsert = audit_user('basic_info',@user.id,'monitor')
  end

  def meetings_details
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

        def audits_session
              respond_to do |format|
      format.js
         end


        end

        def editpatient
    @user = User.where(:id => params[:id]).first
               # @user.update_attributes(screen_name: params[:screen_name],first_name: params[:first_name],last_name: params[:last_name],gender: params[:gender],age_group: params[:age_group],location: params[:location])
                #redirect_to basic_info_user_path(:id => @user.id)
                  @user.update_attribute(:screen_name, params[:screen_name])
  end

  def user_details
    @user = User.where(id: params[:id]).first
                @helathcoachuser = UserHealthcoach.where(:user_id => params[:id])
    respond_to do |format|
      format.js
    end
   end

  def set_status
    @user = User.unscoped.where(:id => params[:id]).first
    account_status_id = params[:status] == "active" ? AccountStatus.active_id : AccountStatus.deactive_id
    @user.update_attribute(:account_status_id, account_status_id)
    @user.deliver_account_status_details
    respond_to do |format|
      format.js
    end
  end

        def healthcoach_status
                user = User.unscoped.where(:id => params[:id]).first
                user.update_attributes(health_coach_invited: 1,healthcoach_user_id: current_user.id)
    user.send_heathcoach_notification(user.email,user.id)
    respond_to do |format|
                format.js {redirect_to basic_info_user_path(:id => user.id), turbolinks: false}
                end
  end

       def set_healthcoach
                @user  = User.unscoped.where(:id => params[:id]).first
                @user.update_attributes(health_coach_invited: 0,healthcoach_indicator: 1)
                respond_to do |format|
      format.html
    end
  end
       def set_accountactivation
                @user  = User.unscoped.where(:id => params[:id]).first
                @user.update_attributes(account_status_id: 1)
                respond_to do |format|
                      format.html
               end
      end

  def account_activation
    @user  = User.unscoped.find_by(invitation_token: params[:token])
    redirect_to unauthenticated_root_path if @user.nil?
  end

  def update_password
    @user  = User.unscoped.find_by(invitation_token: params[:token])

    if @user.nil?
      redirect_to unauthenticated_root_path

    elsif @user.update(reset_password_params)
      render :set_accountactivation

    else
      render :account_activation
    end
  end

        def set_activationadmin
               @user  = User.unscoped.where(:id => params[:id]).first
               @user.update_attributes(account_status_id: 1)
               # redirect_to '/users/signin_in'
               reset_session
                respond_to do |format|
                     format.html
                end
       end

     def userdetails_get
               reset_session
                @user= User.unscoped.where(:id => params[:id]).first

    @health_coach_id=""
    @health_coach_type=""
    if (@user.healthcoach_user_id != 0 )

      @health_coach_id=@user.healthcoach_user_id;

      @heal_coach_types=User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id !=0").select("users.*,user_healthcoaches.healthcoach_type").where("user_healthcoaches.user_id = ? AND users.account_status_id = 1",@health_coach_id).first
                        if @heal_coach_types.blank?
                        @health_coach_id=""
            @health_coach_type=""
                        else
      @health_coach_type=@heal_coach_types.healthcoach_type
                        end

    end

    #@healthcoah_smoke = User.where(:healthcoach_type => "Smoking Addiction").order('screen_name asc')
    #@healthcoah_chronic = User.where(:healthcoach_type =>  "Chronic Addiction").order('screen_name asc')
                #@healthcoah_depression = User.where(:healthcoach_type => "Depression").order('screen_name asc')
                @healthcoah_smoke = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where("user_healthcoaches.healthcoach_type = ? AND users.account_status_id = 1","Smoking Addiction")
                @healthcoah_chronic = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where("user_healthcoaches.healthcoach_type = ? AND users.account_status_id = 1","Chronic Condition")
                @healthcoah_depression = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where("user_healthcoaches.healthcoach_type = ? AND users.account_status_id = 1","Depression")
                #@userpay  = UserPayment.unscoped.where(:user_id => params[:id]).first
               # @user.update_attributes(health_coach_invited: 0,healthcoach_indicator: 1)
                respond_to do |format|
            format.html{ render :layout => false }
        end
      end


      def userdetails_insert
               registered_date = Time.now.to_date
               subs_end_date = Date.today >> params[:subs_months].to_i
               @user  = User.unscoped.where(:id => params[:id]).first


              #session tracking


             @audit_insert = Audit.new( user_id: params[:id],module_name:  "healthcoach",
start_time: params[:start_time],end_time: params[:end_time],location:  "app_healthcoach_invite",created_at: Time.now,updated_at: Time.now,parent_start_time: Time.now,
healthcoach_user_id: params[:healthcoach_user_id],spent_minutes: params[:minutes],actions: 'invite')
             @audit_insert.save()



               time_zone = @user.time_zone
               # @userpay_insert = UserPayment.new( user_id: params[:id],registered_date:  registered_date, subs_start_date:  registered_date,subs_end_date: subs_end_date,total_month: params[:subs_months],discount: params[:discount],total_amount: params[:total_amount],credit_card_name: params[:user][:credit_card_name],credit_card_type: params[:user][:credit_card_type],credit_card_number: params[:user][:credit_card_number],exp_month: params[:select][:month],exp_year: params[:select][:year],cvv: params[:user][:cvv],updated_by: @user.id,doctor_id: params[:user][:healthcoach_user_id], created_at: Time.now,updated_at: Time.now)
               # @userpay_insert.save()
               if (@user.healthcoach_user_id != 0)
               SendNotification.send_email_to_disablehealth(@user.healthcoach_user_id, @user.id)
               end
                @current_time=Time.new
               @user.update_attributes(healthcoach_user_id: params[:healthcoach_user_id],healthcoach_indicator: 1,"healthcoach_invited_date_time" => @current_time )
               @helath_coach = User.unscoped.where(:id => params[:healthcoach_user_id]).first
               SendNotification.send_email_to_health(@helath_coach.email,@helath_coach.id,@user.id)
               #redirect_to '/users/userdetails_insert'
               # redirect_to 'users/userdetails_insert'
                 respond_to do |format|
                   format.js
                 end
       end


        def weight_logs
          @user = User.where(id: params[:id]).first
          @weightlogs = WeightLog.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id).order("created_at DESC")
          @auditinsert = audit_user('weight_logs',@user.id,'monitor')
        end

  def change_status
    @user = User.unscoped.where(:id => params[:id]).first
    account_status_id = params[:status] == "active" ? AccountStatus.active_id : AccountStatus.deactive_id
    @user.update_attribute(:account_status_id, account_status_id)
    @user.deliver_account_status_details
    respond_to do |format|
      format.js
    end
  end

  def set_profile
    @user = User.where(:invitation_token => params[:token]).first
    respond_to do |format|
      format.html
    end
  end

  def edit_profile
    @user = User.where(:invitation_token => params[:token]).first
    respond_to do |format|
      format.html
    end
  end

  def update_profile
    @user = User.where(:invitation_token => params[:token]).first
    if @user.update(user_params)
      @user.deliver_invitation
      redirect_to show_profile_users_path(:token => @user.invitation_token)
    else
      redirect_to edit_profile_users_path(:token => @user.invitation_token)
    end
  end

  def show_profile
    @user = User.where(:invitation_token => params[:token]).first
    respond_to do |format|
      format.html
    end
  end

  def edit
    #@user = current_user
                @user = User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").where(:id => current_user.id).first
    respond_to do |format|
      format.html
    end
  end

  def update
    @user = current_user
    if @user.update(user_params)
                         unless params[:user][:encrypted_password].blank?
                             my_password = BCrypt::Password.create( params[:user][:encrypted_password])
                             @user.update_attribute(:encrypted_password, my_password)
                               #current_user = @user
                             end
                             if current_user.is_superadmin !=true
                                 SendNotification.send_email_superadmin(current_user.id)
                             end
           flash[:notice] = 'User updated successfully &nbsp;'

    else
      flash[:alert] = 'User can not be uptate. &nbsp;'
    end
    redirect_to edit_user_path(current_user.id)
  end

  def journals
    @user = User.where(id: params[:id]).first
    @journals = Journal.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id).order("created_at DESC")
                @auditinsert = audit_user('journals',@user.id,'monitor')

  end

        def therapists
                 @user = User.where(id: params[:id]).first
                 @therapist = Therapist.joins("INNER JOIN  users  on  therapists.parent_id = users.id").select("therapists.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC")
                 @auditinsert = audit_user('therapists',@user.id,'monitor')
         end

        def payments
                @user = User.where(id: params[:id]).first
                @payment = UserPayment.joins("INNER JOIN  users  on  user_payments.doctor_id = users.id ").select("user_payments.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC")
                @auditinsert = audit_user('user_payments',@user.id,'monitor')
        end

        def inactive_healthcoach
             @userpay  = UserPayment.unscoped.where(:user_id => params[:id]).first(:order => "id desc", :limit => 1)
             unless @userpay.blank?
                 if(@userpay.subs_end_date < Time.now)
                    current_user.update_attributes(health_coach_invited: 0,healthcoach_indicator: 0)
                 end
             end
        end

        def payments_edit
                @user = User.where(id: params[:id]).first
                @payment = UserPayment.joins("INNER JOIN  users  on  user_payments.user_id = users.id").select("user_payments.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC")
               # @auditinsert = audit_user('user_payments',@user.id,'monitor')
                # redirect_to payments_edit_user_path(:id => @user.id)
                respond_to do |format|
        format.js
      end
        end

       def creditcard
              @user = User.where(id: params[:id]).first
              @creditcard = UserPayment.joins("INNER JOIN  users  on  user_payments.user_id = users.id").select("user_payments.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC").first
               @auditinsert = audit_user('creditcard',@user.id,'monitor')
         end

        def creditupdate
          @userpayment = UserPayment.where(id: params[:id]).first
          @userpayment.update_attributes(credit_card_name: params[:user_payment][:credit_card_name], credit_card_type: params[:user_payment][:credit_card_type],
            credit_card_number: params[:user_payment][:credit_card_number],cvv: params[:user_payment][:cvv],
             exp_month: params[:select][:month],exp_year: params[:select][:year],updated_by: current_user.id,updated_at: Time.now)
            @userpayment.save()
            @creditcard = UserPayment.joins("INNER JOIN  users  on  user_payments.user_id = users.id").select("user_payments.*,users.first_name,users.last_name").where("user_payments.id = ?",params[:id]).order("created_at DESC").first
             respond_to do |format|
        format.js
      end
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
                  #@therapist = Therapist.where(:user_id => @user.id).order("created_at DESC")
 @therapist = Therapist.joins("INNER JOIN  users  on  therapists.parent_id = users.id").select("therapists.*,users.first_name,users.last_name").where(:user_id => @user.id).order("created_at DESC")
                  #redirect_to basic_info_user_path(:id => user.id)
                   #redirect_to(@user.id)

                end
                 respond_to do |format|
        format.js
      end
        end

        def pains

                @user = User.where(id: params[:id]).first
    @pains = Pain.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id,:status => 'active').order("scheduling_date DESC,scheduling_time DESC")
              @auditinsert = audit_user('pains',@user.id,'monitor')

  end

        def depressions
            @user = User.where(id: params[:id]).first
            @depressions = DepressionWidget.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id,:status => 'active').order("created_at DESC")
            @dep_reults = DepressionResult.where(:user_id => @user.id,:healthcoach_user_id => @user.healthcoach_user_id ).order("created_at DESC")
           @auditinsert = audit_user('depressions',@user.id,'monitor')

       end

        def report
    @user = User.where(id: params[:id]).first
    @goal_setting = @user.goal_setting
    unless @goal_setting.blank?
      @weekly_report = UserDrugData.weekly_report(@goal_setting, nil, true)
      @monthly_report = UserDrugData.monthly_report(@goal_setting, nil)
    end
                @auditinsert = audit_user('smoking_report',@user.id,'monitor')

  end

  def old_destroy
    User.find(params[:id]).destroy
    flash[:success] = "User has been deleted successfully"
    redirect_to users_path
  end

        def destroy
        @user_ids = Forum.where(from_user_id: params[:id])
        if @user_ids.blank?
          User.find(params[:id]).destroy
                  flash[:success] = "User has been deleted successfully"
                 redirect_to users_path
       else
            @user_ids.each do |foru|
                 forums = Forum.where(id: foru.parent_id).first
                 unless forums.blank?
                 if  forums.comment_count.to_i > 0
                 forums.update_attribute(:comment_count, forums.comment_count - 1)
                 end
                end
            end
            if @user_ids.last
                     User.find(params[:id]).destroy
                     flash[:success] = "User has been deleted successfully"
                 redirect_to users_path
           end


        end
        end

  private

  def user_params_old
      params.require(:user).permit(:account_status_id, :first_name, :last_name, :screen_name, :gender, :age_group, :phone, :preferred, :location, :avatar,
:healthcoach_indicator, user_circle_roles_attributes: [:circle_id, :user_id, :role_id, :relationship_type_id])
       end

       def user_params
      params.require(:user).permit(:account_status_id, :first_name, :last_name, :screen_name, :gender, :age_group, :phone, :preferred, :location, :avatar,:healthcoach_indicator,
:credit_card_name,  :credit_card_type, :credit_card_number, :month, :year, :cvv,:healthcoach_user_id, :focus, :licenses_and_certifications, :clinical_approaches, :years_of_experience, :description,
user_circle_roles_attributes: [:circle_id, :user_id, :role_id, :relationship_type_id])
       end

  def reset_password_params
    params.require(:user).permit(:password, :password_confirmation).merge(account_status_id: 1, invitation_token: nil)
  end
end
