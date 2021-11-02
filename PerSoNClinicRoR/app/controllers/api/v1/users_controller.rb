include Api::V1::UsersHelper
class Api::V1::UsersController < Api::V1::BaseController
  def basic_info
    circles = current_user.user_circle_roles

    if circles.blank?
      failure_response("No records found")
    else
      success_array_response("Record found", nil, circles, UserCircleRoleSerializer)
    end
  end

  def healthcoaches_list
    result = User.joins("INNER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").order("users.screen_name ASC")

    if result.blank?
      failure_response("No records found")
    else
      success_array_response("Success", nil, result, HealthcoachListSerializer)
    end
  end

  def specific_healthcoach
    result = User.joins("INNER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").find_by(id: params[:id])
    if result.blank?
      failure_response("No records found")
    else
      success_response("Success", nil, result, HealthcoachListSerializer)
    end
  end

  def therapiests_health_coaches_list
    result =  User.joins("INNER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id").select("users.*,user_healthcoaches.healthcoach_type").joins(:counsellor_type).where(counsellor_types: {name: params[:counsellor_type]}).order("users.screen_name ASC")

    if result.blank?
      failure_response("No records found")
    else
      success_array_response("Success", nil, result, HealthcoachListSerializer)
    end
  end

  def check_user_subscription
    user = User.find_by(id: params[:id]);
    data = {
      is_subscription_exists: user&.subscription&.status === "active" ? true : false,
      user_counsellor_type: user&.attached_counsoller_type,
      user_counsellor_screen_name: User.find_by(id: user&.healthcoach_user_id)&.name
    }
    render :json => {status: "success", code: 200, meta: nil, data:data  }
  end

  def membership_history_list
    result =  User.joins("INNER JOIN membership_histories on membership_histories.user_healthcoach_id = users.id")
    .joins("INNER JOIN user_healthcoaches on user_healthcoaches.user_id = users.id")
    .where("membership_histories.user_id = ?", current_user.id)
    .select("users.*, user_healthcoaches.healthcoach_type, membership_histories.created_at as membership_created_at, membership_histories.amount as subscription_plan_amount")
    .order("membership_histories.created_at DESC")

    if result.blank?
      failure_response("No records found")
    else
      success_array_response("Success", nil, result, MembershipHistorySerializer)
    end
  end

  def get_recipient_list
    recipients =  User.joins(:subscription)
    .where(subscriptions: { creator_id: current_user.id, status: "active" })
    .where.not(subscriptions: { user_id: current_user.id })
    .order("users.created_at DESC")

    if recipients.blank?
      failure_response("No records found")
    else
      success_array_response("Success", nil, recipients, RecipientSerializer)
    end
  end

  def update_profile
    user = current_user
    if user.blank?
      failure_response("No records found")
    else
      message = validate_user_fields(params[:age_group], params[:gender], params[:preferred])
      unless params[:relationship_type].blank?
        rt = RelationshipType.where(name: params[:relationship_type])
        if rt.blank?
          message = "relationship_type not found."
        else
          user.user_circle_roles.first.update_attributes(relationship_type_id: rt.first.id) if user.user_circle_roles.first.role_name == 'Support Member'
        end
      end

      if params[:phone].blank?
        user.update_attributes(:phone => nil, :phone_status => nil, :activation_code => nil)
      else
        unless (user.phone == params[:phone] && user.phone_status == 'ACTIVATED')
          message = "Phone number needs to be verified first"
        end
      end

      if message.blank?
        puts params[:pain_module]
        puts params[:depression_module]
        puts params[:smoking_module]
        puts params[:healthcoach_indicator]
        user.update(update_user_params)

        unless params[:avatar].blank?
          user.update_attributes(avatar: params[:avatar])
        end
        unless params[:background_image].blank?
          user.update_attributes(background_image: params[:background_image])
        end
        if(params[:healthcoach_indicator] == "0")
          user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator],healthcoach_user_id: 0)
        end

        #data = user.as_json(only:[:id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred,:sms_subscription,:phone_status,:relationship_type,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id], methods: [:avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url ], include: { user_circle_roles: { only: [:circle_id], methods: :role_name }})
        circles = current_user.user_circle_roles
        success_array_response("User profile updated.", nil, circles, UserCircleRoleSerializer)
        #render :json => {status: "success", code: 200,  message: "User profile updated.", meta: nil, data:data}
      else
        failure_response(message)
      end
    end
  end

  def change_password
    message = validate_change_password_fields(params[:current_password], params[:password], params[:password_confirmation])
    if message.blank?
      user = current_user
      user.update_attributes(password: params[:password])
      success_message_response("Password changed successfully. Please sign in with your new password.")
    else
      failure_response(message)
    end
  end

  def change_subscription
    message = validate_change_sms_fields(params[:sms_subscription])
    if message.blank?
      user = current_user
      user.update_attributes(sms_subscription: params[:sms_subscription])
      success_message_response("Subscription updated successfully.")
    else
      failure_response(message)
    end
  end

  def subscription_date
    message = validate_change_sms_fields(params[:subscription_date])
    if message.blank?
      user = current_user
      user.update_attributes(subscription_date: params[:subscription_date])
      success_message_response("Subscription Date updated successfully.")
    else
      failure_response(message)
    end
  end



  def change_healthcoach_old
    @userpay  = UserPayment.where(:user_id => current_user.id).last
    #if params[:healthcoach_indicator] == 1
    if(params[:healthcoach_indicator] == "1")
      unless @userpay.blank?
        if(@userpay.subs_end_date <= Time.now)
          render :json => {status: "success", code: 200,  message: "Need_to_renew", meta: nil, data: @userpay.subs_end_date  }
        else
          render :json => {status: "success", code: 200,  message: "Already_subcription_exists", meta: nil, data: @userpay.subs_end_date }
        end
      else
        current_user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator])
        render :json => {status: "success", code: 200,  message: "Need_to_renew", meta: nil, data: 'user not updated'}
      end
    else
      current_user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator])
      render :json => {status: "success", code: 200,  message: "disable_subscription", meta: nil, data: @userpay.subs_end_date }
    end

  end


  def change_healthcoach
    @user  = User.where(:id => current_user.id).last
    if(params[:healthcoach_indicator] == "1")
      if (@user.healthcoach_user_id.to_i == 0)
        render :json => {status: "success", code: 200,  message: "Need_to_renew", meta: nil, data: "We need to update helathcoach user" }
      else
        current_user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator])
        render :json => {status: "success", code: 200,  message: "Already_helathcoach_exists", meta: nil, data: "Alreday helathcoach user exsits" }
      end
    else
      SendNotification.send_email_to_disablehealth(@user.healthcoach_user_id,current_user.id)
      current_user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator],healthcoach_user_id: 0)
      render :json => {status: "success", code: 200,  message: "disable_subscription", meta: nil, data: "Disabled helathcoach" }
    end
  end


  def healthcoach_update
    user = current_user
    if(params[:healthcoach_indicator] == "1")
      user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator])
    else
      user.update_attributes(health_coach_invited: 0,healthcoach_indicator: params[:healthcoach_indicator],healthcoach_user_id: 0)
    end
    circles = user.user_circle_roles
    if(params[:healthcoach_indicator] == "0")
      SendNotification.email_user_reject(current_user.id)
    end
    success_array_response("Success", nil, circles, UserCircleRoleSerializer)
  end

  def forum_countreset
    user = current_user
    user.update_attributes(forum_count: 0)
    success_message_response("success")
  end

  def circle_feeds
    circle_id = current_user.circles.first.id
    # user_wall_ids = UserWall.where("circle_id = ? AND user_id = ?", circle_id, current_user.id).pluck(:wall_id)

    user_wall_ids = []
    all_user_wall_ids = UserWall.where("circle_id = ? AND user_id = ?", circle_id, current_user.id).pluck(:wall_id)
    all_user_wall_ids.each do |uw|
      user_wall_ids << uw if UserWall.where(wall_id: uw).count > 1
    end

    walls = Wall.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND circle_id = ? AND (shared_with = ? OR id in (?)) AND healthcoach_indicator = ?", circle_id, "all", user_wall_ids,current_user.healthcoach_indicator).paginate(page: params[:page], per_page: params[:per_page])

    #walls = Wall.where('abuse_action != ? OR abuse_action is null', "Approved").where("parent_id is null AND circle_id = ? AND (shared_with = ? OR id in (?))", circle_id, "all", user_wall_ids).page(params[:page]).per(params[:per_page])
    if walls.blank?
      failure_response("No records found")
    else
      meta = { total_pages: walls.total_pages}
      success_array_response("Records found", meta.as_json, walls, WallSerializer)
    end
  end

  def activity
    require 'json'
    activities = []

    marray = params[:module_accessed]

    marray.each do |m|
      activity = UserActivity.new(
        user_id: current_user.id,
        module_name: m["module_name"],
        location: m["location"],
        start_time: Time.at(m["start_time"].to_f).utc,
        end_time: Time.at(m["end_time"].to_f).utc,
        parent_start_time: Time.at(m["parent_start_time"].to_f).utc
      )
      unless m["read_attribute_ids"].blank?
        m["read_attribute_ids"].each do |d|
          if m["module_name"] == "Library" && (d["view_start_time"] == 0 || d["view_start_time"].blank?)
          else
            activity.activity_details << ActivityDetail.new(
              user_id: current_user.id,
              activity_module_name: m["module_name"],
              activity_type: "Read",
              activity_attribute_id: d["id"].to_i,
              start_time: Time.at(d["start_time"].to_f).utc,
              end_time: Time.at(d["end_time"].to_f).utc,
              view_start_time: Time.at(d["view_start_time"].to_f).utc,
              view_end_time: Time.at(d["view_end_time"].to_f).utc
            )
          end
        end
      end

      unless m["write_attribute_ids"].blank?
        write_ids = m["write_attribute_ids"].split(",")
        write_ids.each do |d|
          activity.activity_details << ActivityDetail.new(
            user_id: current_user.id,
            activity_module_name: m["module_name"],
            activity_type: "Write",
            activity_attribute_id: d.to_i,
            start_time: Time.at(m["start_time"].to_f).utc,
            end_time: Time.at(m["end_time"].to_f).utc,
          )
        end
      end
      activities << activity
    end
    if activities.each(&:save)
      render :json => {status: "success", code: 200,  message: "User activity recorded.", meta: nil, data: nil}
    else
      failure_response("Activity can not be created")
    end
  end

  def relationship_types
    relationships = RelationshipType.all

    if relationships.blank?
      failure_response("No records found")
    else
      success_array_response("Record found", nil, relationships, RelationshipTypeSerializer)
    end
  end

  def email_user_reject
    @user = User.where(:id => params[:id]).first
    @admin = User.where(:id => @user.healthcoach_user_id)
    SendNotification.email_user_reject(params[:id])
  end

  def healthcoach_state
    @user  = User.where(:id => current_user.id).last
    @health_coach_state=0

    if (@user.healthcoach_user_id != 0)

      @health_coach_id=@user.healthcoach_user_id;

      @heal_coach_types=User.joins("LEFT OUTER JOIN user_healthcoaches on user_healthcoaches.user_id !=0").select("users.*,user_healthcoaches.healthcoach_type").where("user_healthcoaches.user_id = ? AND users.account_status_id = 1",@health_coach_id).first



      if @heal_coach_types.blank?



        @health_coach_state=0
      else
        @health_coach_state=1
      end
    end



    render :json => {status: "success", code: 200,  message: "healthcoach_state", meta: nil, data: @health_coach_state}
  end
  def subscribe
    error_message = "Unprocessable entity" if params[:type].blank?
    error_message = "Need to pass healthcoach id" if params[:healthcoach_user_id].blank?
    return failure_response(error_message) if error_message.present?
    healthcoach_indicator = params[:type] == "subscribe" ? 1 : 0
    healthcoach_user_id = params[:type] == "subscribe" ? params[:healthcoach_user_id] : 0
    if current_user.update(healthcoach_user_id: healthcoach_user_id, healthcoach_indicator: healthcoach_indicator)
      current_user.send_subscription_mail params
    end
    render :json => {status: "success", code: 200,  message: "#{params[:type].to_s.capitalize} successfull", meta: nil, data: nil}
  end

  def get_subscribed_healthcoach
    user = User.find(current_user.healthcoach_user_id) if current_user.healthcoach_user_id and current_user.healthcoach_user_id != 0
    data = { "user_image" => current_user.avatar.options[:default_url] }
    data = {"healthcoach_id" => user.id, "healthcoach_name" => user.full_name, "healthcoach_image" => user.avatar.url(:thumb)} if user.present?
    render :json => {status: "success", code: 200,  message: "subscribed_healthcoach", meta: nil, data: data}
  end

  def update_user_healthcoach
    if !is_upgrading
      if membership_histories_count < Subscription::MEMBERSHIP_HISTORY_COUNT
        old_hc = User.find_by(id: current_user.healthcoach_user_id)
        if update_healthcoach
          current_user.meetings.where("actual_start_time IS NULL AND start_time >= ?", Time.now).destroy_all
          new_hc = User.find_by(id: params["healthcoach_user_id"])
          send_emails_on_update_healthcoach(new_hc, old_hc)
          data = { counsellor_type: current_user.attached_counsoller_type }
          success_response("Success", nil, current_user, MarketingUserSerializer)
        else
          render json: { status: "failed", code: 422,  message: "User healthcoach not updated" }
        end

      else
        render json: { status: "failed", code: 422,  message: "You already have attended three meetings in this month, that's why you cannot change your counsellor." }
      end
    else
      render json: { status: "failed", code: 422,  message: "You can not change your membership from Standard to Premium" }
    end
  end

  private

  def send_emails_on_update_healthcoach(new_hc, old_hc)
    SendNotification.send_patient_attached_notification(new_hc.email.downcase, current_user.name)
    SendNotification.send_patient_removed_notification(old_hc.email.downcase, current_user.name)
    SendNotification.send_hc_added_notification(current_user.email.downcase, old_hc.name, new_hc.name)
  end

  def update_healthcoach
    if down_grade_required?
      stripe_response = DownGradeSubscriptionService.update_subscription(current_user)
      send_payment_success_notification stripe_response[:invoice_id]
    end
    current_user.update(healthcoach_user_id: params[:healthcoach_user_id].to_i)
  end

  def is_upgrading
    current_user.attached_counsoller_type == 'Health/Life Style Coaches' && user_counsellor_after_update == 'Therapiests'
  end

  def down_grade_required?
    current_user.attached_counsoller_type == 'Therapiests' && user_counsellor_after_update == 'Health/Life Style Coaches'
  end

  def user_counsellor_after_update
    User.find_by_id(params[:healthcoach_user_id].to_i)&.counsellor_type&.name
  end

  def membership_histories_count
    current_user.meetings.where("actual_start_time IS NOT NULL AND actual_start_time >= ?", 30.day.ago).count
  end

  def update_user_params
    params.permit(:email, :password, :screen_name, :first_name, :last_name, :age_group , :gender, :city, :state, :location, :pain_module, :depression_module, :smoking_module, :healthcoach_indicator, :preferred, :healthcoach_user_id)
  end

  def send_payment_success_notification invoice_id
    subscription = Subscription.find_by(user_id: @current_user.id)
    recipt = Stripe::Invoice.retrieve(invoice_id)

    SendNotification.send_payment_success_notification(@current_user.email.downcase, recipt.invoice_pdf)
  end
end
