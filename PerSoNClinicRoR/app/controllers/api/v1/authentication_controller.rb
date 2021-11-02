include Api::V1::AuthenticationHelper
class Api::V1::AuthenticationController < Doorkeeper::TokensController

  def accept_invitation
    message = check_client_id_and_secret
    message = valid_user_data(params[:email], params[:registration_id], params[:password]) if message.blank?
    if message.blank?
      member = User.where('lower(email) = ?', params[:email].downcase).first
      if member.is_deactive?
        message = "Your account is deactive. You will be notified when your account is activated."
        render :json => {status: "success", code: 403,  message: message, meta: nil, data:nil}

      else
        User.accept_invitation!(:invitation_token => params[:registration_id], :password => params[:password])

        response = strategy.authorize
        if response.status == :ok
          body = {status: "success", code: 200,  message: "Signed in successfully.", meta: nil, data:response.body}
          user = User.find(response.token.resource_owner_id) rescue nil

          unless user.nil?
            # Add extra parameters
            body[:data][:user] = user.as_json(only:[:id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred,:sms_subscription,
                                              :phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited,:forum_count], methods: [:avatar_url_small, :avatar_url_thumb, :avatar_url_original ], include: { user_circle_roles: { only: [:circle_id],
                                                                                                                                                                                                                                                                                                     methods: :role_name }})
          end
        end
        self.headers.merge! response.headers
        self.response_body = body.to_json
        self.status        = response.status
      end
    else
      render :json => {status: "failure", code: 401,  message: message, meta: nil, data:nil}
    end
  end

  def accept_invitation_healthcoach
    message = check_client_id_and_secret
    puts params[:email]
    puts params[:verification_code]
    puts params[:password]
    invitation_token = nil
    message = valid_user_verification(params[:email], params[:verification_code], params[:password])
    if message.blank?
      user = User.find_by_email(params[:email])
      user.update_attributes(:password => params[:password],:password_confirmation => params[:password_confirmation],:invitation_token => invitation_token,:invited_by_id => nil,:invited_by_type => nil,:account_status_id => 1,:invitation_accepted_at => DateTime.now)
      #user.create_circle
      cir = UserCircleRole.where("user_id= ?", user.id).first
      if cir.blank?
        user.create_circle
      else
        ucir = Circle.where("owner_id= ?", user.id).first
        if ucir.blank?
          circle=Circle.new(owner_id: user.id)
          circle.save
        end
      end

      #User.accept_invitation!(:email => params[:email], :password => params[:password])
      data = {:user => User.find_by_email(params[:email]).as_json(only: [:id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred ,:sms_subscription,
                                                                         :phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited,:forum_count,:app_language],methods: [:has_goal_settings, :has_support_members, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :relationship_type], include: { user_circle_roles: { only: [:circle_id], methods: :role_name }})}
      render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}


    else
      render :json => {status: "failure", code: 401,  message: message, meta: nil, data:nil}
    end
  end

  def module_selection
    message = check_client_id_and_secret
    #message = valid_users(params[:email])
    puts params[:email]
    user = User.find_by_email(params[:email])
    if user.blank?
      render :json => {status: "failure", code: 200,  message: "Email ID does not exists" , meta: nil, data:0}

    else
      user.update_attributes(:pain_module => params[:pain_module], :depression_module => params[:depression_module], :smoking_module => params[:smoking_module])
      count = params[:pain_module] + params[:depression_module] + params[:smoking_module]
      data = {:user => User.find_by_email(params[:email]).as_json(only: [:id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred ,:sms_subscription,
                                                                         :phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited,:forum_count,count],methods: [:has_goal_settings, :has_support_members, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :relationship_type], include: { user_circle_roles: { only: [:circle_id], methods: :role_name}})}
      render :json => {status: "success", code: 200,  message: "Record found", meta:nil, data: data.as_json}
      #render :json => {status: "Sucess", code: 200,  message: count , meta: nil, data:1 }
    end
  end


  def health_check
    message = check_client_id_and_secret
    message = valid_users(params[:email])
    puts message
    #message
    if (message == 0)
      render :json => {status: "smoke", code: 200,  message: "Your Email ID does not exist" , meta: nil, data:0}
    elsif(message == 1)
      render :json => {status: "health", code: 200,  message: "Your need to verify Code" , meta: nil, data:1}
    elsif(message == 2)
      render :json => {status: "health_exist", code: 200,  message:"Email already exists as a Health Coach. Please login with your credentials!!" , meta: nil, data:2}
    elsif(message == 3)
      render :json => {status: "self_exist", code: 200,  message: "Email already exists in Selp-Help. Please login with your credentials!!" , meta: nil, data:3}
    elsif(message == 4)
      render :json => {status: "support", code: 200,  message: "support" , meta: nil, data:4}
    elsif(message == 5)
      render :json => {status: "self_exist_activation", code: 200,  message: "Email already exists in Selp-Help. Please verify your account using activation link in email!!" , meta: nil, data:5}
    end

  end

  def get_started_info
    is_licensed = params["is_licensed"]
    license_type = params["license_type"]
    first_name = params["first_name"]
    last_name = params["last_name"]
    email = params["email"]
    resume = params["resume"]

    MailNotifier.send_get_started_info_email(is_licensed, license_type, first_name, last_name, email, resume).deliver_now

    render :json => {status: "success", code: 200,  message: "We've saved your information, we will contact you once it is processed.", meta: nil, data:nil}
  end

  def sign_in
    message = check_client_id_and_secret
    message = valid_user_login_data(params[:email], params[:password]) if message.blank?
    if message.blank?
      response = strategy.authorize
      if response.status == :ok
        body = {status: "success", code: 200,  message: "Signed in successfully.", meta: nil, data:response.body}
        user = User.find(response.token.resource_owner_id) rescue nil

        unless user.nil?
          # Add extra parameters
          unless( params[:lat].nil? and params[:lng].nil?)
            result = Geocoder.search("#{params[:lat]}, #{params[:lng]}")
            c = ISO3166::Country.new(result[0].country_code)
            Rails.logger.info("Country: #{result[0].country_code}, International Prefix: #{c.country_code}")
          end
          unless params[:app_language].blank?
            user.update_attributes(:app_language => params[:app_language])
          end
          body[:data][:is_user_subscribtion_exists] = user&.subscription&.status === "active" ? true : false
          body[:data][:counsellor_atteched_to_user] = user.attached_counsoller_type
          body[:data][:counsellor_attached_screen_name] = ''
          body[:data][:counsellor_attached_screen_name] = User.find_by(id: user.healthcoach_user_id)&.name if user.healthcoach_user_id


          body[:data][:user] = user.as_json(only:[:id, :screen_name, :first_name, :last_name, :email, :age_group, :gender, :city, :state, :location, :phone, :preferred, :sms_subscription, :subscription_date,:phone_status,:healthcoach_indicator,:pain_module,:depression_module,:smoking_module,:healthcoach_user_id,:health_coach_invited,:forum_count,:app_language], methods: [:has_goal_settings, :has_support_members, :avatar_url_small, :avatar_url_thumb, :avatar_url_original, :background_image_url, :relationship_type], include: { user_circle_roles: { only: [:circle_id],
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        methods: :role_name }})
          body[:data][:multimedia_upload_settings] = Rails.configuration.multimedia_upload_settings
          body[:data][:wall_notification_token] = user.get_notification_token
          unless params[:timezone].blank?
            user.update_attributes(:time_zone => params[:timezone])
          end
        end
      end
      self.headers.merge! response.headers
      self.response_body = body.to_json
      self.status        = response.status
    else
      render :json => {status: "failure", code: 401,  message: message, meta: nil, data:nil}
    end
  end

  def check_client_id_and_secret
    message = ""
    app = OauthApplication.where(:uid => params[:client_id], :secret => params[:client_secret]).first
    message = "Invalid client_id or client_secret." if app.blank?
    message = "Invalid grant type." if params[:grant_type] != "password"
    message
  end

  def sign_out
    unless params[:access_token].blank?
      params["token"] = params[:access_token]
      if revoke_token#(params[:access_token])
        render :json => {status: "success", code: 200,  message: "Signed out successfully.", meta: nil, data:nil}
      else
        render :json => {status: "failure", code: 401,  message: "Invalid access token.", meta: nil, data:nil}
      end
    else
      render :json => {status: "failure", code: 401,  message: "Access token can not be blank.", meta: nil, data:nil}
    end
  end

  def sign_up_with_marketing
    message = check_client_id_and_secret
    message = valid_user_signup_data_withoutcode(params[:email], params[:screen_name], params[:first_name], params[:last_name],params[:gender], params[:age_group], params[:phone], params[:location], params[:password], params[:password_confirmation], params[:verification_code], params[:isMarketing]) if message.blank?
    if message.blank?
      user = User.where('lower(email) = ?', params[:email].downcase).first
      if user.blank?
        user = User.new({
                          email: params[:email],
                          screen_name: params[:screen_name],
                          first_name: params[:first_name],
                          last_name: params[:last_name],
                          gender: params[:gender],
                          age_group: params[:age_group],
                          phone: params[:phone],
                          location: params[:location],
                          password: params[:password],
                          password_confirmation: params[:password_confirmation],
                          app_language: params[:app_language],
                          account_status_id: AccountStatus.deactive_id,
                          invitation_accepted_at: DateTime.now,
                          is_marketing: true
        })

        if user.save(validate: false)
          user.create_circle
          code = SecureRandom.hex(3)
          UserVerification.create(email: user.email.downcase, verification_code: code)
          UserVerification.send_verification_code(user.email.downcase, code)
          render :json => {status: "success", code: 200,  message: "Signed up successfully.", meta: nil, data:nil}
        else
          render :json => {status: "failure", code: 422,  message: user.errors, data: nil}

        end
      else
        render :json => {status: "failure", code: 422,  message: "User already exists", data: nil}
      end
    else
      render :json => {status: "failure", code: 401,  message: message, meta: nil, data:nil}
    end
  end

  def verify_code_from_marketing
    user_verification = UserVerification.find_by(email: params[:email].downcase, verification_code: params[:code])

    if user_verification
      user = User.find_by_email params[:email].downcase
      user.accept_invitation!
      user.account_status_id = AccountStatus.active_id
      user.save
      user_verification.destroy
      render :json => {status: "success", code: 200,  message: "Account activated successfully!", meta: nil, data:nil}
    else
      render :json => {status: "failure", code: 422,  message: "Invalid code!", data: nil}
    end
  end


  def sign_up
    message = check_client_id_and_secret
    message = valid_user_signup_data(params[:email], params[:screen_name], params[:first_name], params[:last_name], params[:gender], params[:age_group], params[:phone], params[:location], params[:password], params[:password_confirmation], params[:verification_code]) if message.blank?
    if message.blank?
      uv = UserVerification.where('lower(email) = ? AND verification_code = ?', params[:email].downcase, params[:verification_code]).first
      uv.update_attributes(is_verified: true)
      user = User.where('lower(email) = ?', params[:email].downcase).first
      if user.blank?
        user = User.new({
                          email: params[:email],
                          screen_name: params[:screen_name],
                          first_name: params[:first_name],
                          last_name: params[:last_name],
                          gender: params[:gender],
                          age_group: params[:age_group],
                          phone: params[:phone],
                          location: params[:location],
                          password: params[:password],
                          password_confirmation: params[:password_confirmation],
                          app_language: params[:app_language],
                          account_status_id: AccountStatus.active_id,
                          invitation_accepted_at: DateTime.now
        })

        if user.save
          user.create_circle
          render :json => {status: "success", code: 200,  message: "Signed up successfully.", meta: nil, data:nil}
        else
          render :json => {status: "failure", code: 422,  message: user.errors, data: nil}

        end
      else
        user.password = params[:password]
        user.accept_invitation!
        if user.update_attributes(screen_name: params[:screen_name],
                                  first_name: params[:first_name],
                                  last_name: params[:last_name],
                                  gender: params[:gender],
                                  age_group: params[:age_group],
                                  phone: params[:phone],
                                  location: params[:location],
                                  invitation_accepted_at: DateTime.now,
                                  app_language: params[:app_language],
                                  account_status_id: AccountStatus.active_id)
          render :json => {status: "success", code: 200,  message: "Signed up successfully.", meta: nil, data:nil}
        else
          render :json => {status: "failure", code: 422,  message: user.errors, data: nil}
        end
      end
    else
      render :json => {status: "failure", code: 401,  message: message, meta: nil, data:nil}

    end
  end

  def sign_up_withoutcode
    message = check_client_id_and_secret
    message = valid_user_signup_data_withoutcode(params[:email], params[:screen_name], params[:first_name], params[:last_name],params[:gender], params[:age_group], params[:phone], params[:location], params[:password], params[:password_confirmation], params[:verification_code], params[:isMarketing]) if message.blank?

    if message.blank?
      #uv = UserVerification.where('lower(email) = ? AND verification_code = ?', params[:email].downcase, params[:verification_code]).first
      #uv.update_attributes(is_verified: true)
      user = User.where('lower(email) = ?', params[:email].downcase).first
      if user.blank?
        user = User.new({
                          email: params[:email],
                          screen_name: params[:screen_name],
                          first_name: params[:first_name],
                          last_name: params[:last_name],
                          gender: params[:gender],
                          age_group: params[:age_group],
                          phone: params[:phone],
                          location: params[:location],
                          password: params[:password],
                          password_confirmation: params[:password_confirmation],
                          app_language: params[:app_language],
                          account_status_id: AccountStatus.deactive_id,
                          invitation_accepted_at: DateTime.now
        })

        if user.save(validate: false)
          user.create_circle
          SendNotification.send_account_activation_notification(user.email,user.id,user.app_language)
          render :json => {status: "success", code: 200,  message: "Signed up successfully.", meta: nil, data:nil}
        else
          render :json => {status: "failure", code: 422,  message: user.errors, data: nil}

        end
      else
        user.password = params[:password]
        user.accept_invitation!
        if user.update_attributes(screen_name: params[:screen_name],
                                  first_name: params[:first_name],
                                  last_name: params[:last_name],
                                  gender: params[:gender],
                                  age_group: params[:age_group],
                                  phone: params[:phone],
                                  location: params[:location],
                                  app_language: params[:app_language],
                                  invitation_accepted_at: DateTime.now,
                                  account_status_id: AccountStatus.active_id)
          render :json => {status: "success", code: 200,  message: "Signed up successfully.", meta: nil, data:nil}
        else
          render :json => {status: "failure", code: 422,  message: user.errors, data: nil}
        end
      end
    else
      render :json => {status: "failure", code: 401,  message: message, meta: nil, data:nil}

    end
  end

end
