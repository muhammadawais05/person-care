Rails.application.routes.draw do
  resources :notifications

  resources :libraries

  resources :walls

  resources :forums

  use_doorkeeper
  #API
  namespace :api, defaults: {format: 'json'} do
    namespace :v1 do
      resources :forgot_password
      resources :authentication do
        post :accept_invitation, :on => :collection
        post :get_started_info, :on => :collection
        post :sign_in, :on => :collection
        post :sign_out, :on => :collection
        post :sign_up, :on => :collection
        post :sign_up_withoutcode, :on => :collection
        post :sign_up_with_marketing, :on => :collection
        post :verify_code_from_marketing, :on => :collection
        post :health_check, :on => :collection
        post :accept_invitation_healthcoach, :on => :collection
        post :module_selection, :on => :collection
      end

      resources :payments, only: :create do
        collection do
          get :check_sponser
          get :check_coupon
          post :cancel_stripe_subscription
        end

        member do
          post :cancel_gift_subscription
        end
      end

      resources :pain do
        post :pain_list, :on => :collection
        post :pain_symptoms, :on => :collection
        post :painsymptoms_list, :on => :collection
        post :pain_types, :on => :collection
        post :painsymptom_questions_list, :on => :collection
        post :painsymptom_answer_list, :on => :collection
        post :get_painsymptom_answer, :on => :collection
        post :pains_widget, :on => :collection
        post :pain_update, :on => :collection
        post :pains_insert, :on => :collection
        post :painsinsert, :on => :collection
        post :painupdate, :on => :collection
        post :weathers_forecast, :on => :collection
        post :weather_list, :on => :collection
        post :pain_reports, :on => :collection
        post :userpain_list, :on => :collection
        post :userpain_daylist, :on => :collection
        post :weather_forecastlist, :on => :collection
        post :pain_reportslist, :on => :collection
        post :pain_detailsbyid, :on => :collection
        post :weather_bycity, :on => :collection
        post :email_pain_report, :on => :collection
        post :pains_symptoms_main, :on => :collection
        post :pains_symptoms_sub, :on => :collection
        post :weathers_forecast_update, :on => :collection
      end


      resources :weightlogs do
        post :weightlog_insert, :on => :collection
        post :weightlog_update, :on => :collection
        post :weightlog_list, :on => :collection
        post :weightlog_reportslist, :on => :collection
        post :share_weightlog_report, :on => :collection
        post :weightlog_delete,  :on => :collection
      end

      resources :depression do
        post :dep_questions, :on => :collection
        post :depression_widgets, :on => :collection
        post :depression_update, :on => :collection
        post :depression_list, :on => :collection
        post :depression_detailsbyid, :on => :collection
        post :depression_reportslist, :on => :collection
        post :depression_result_insert, :on => :collection
        post :depression_resultlist, :on => :collection
        post :share_depression_report, :on => :collection
        post :share_depression_result_report, :on => :collection
        post :email_latitude, :on => :collection
        post :depression_answers_insert, :on => :collection
      end

      resources :forumspost do
        post :forum_most_favorites, :on => :collection
        post :forum_most_comments, :on => :collection
        post :forumtopics, :on => :collection
      end



      resources :circles do
        resources :walls do
          post :high_five, :on => :member
          post :report_abuse, :on => :member
          post :check_sha, :on => :collection
        end
        resources :forums do
          post :high_five, :on => :member
          post :report_abuse, :on => :member
          post :forum_likes, :on => :member
          post :forum_dislikes, :on => :member
          post :forum_most_favorites, :on => :member
          post :forum_most_comments, :on => :member
          post :forum_comment_likes, :on => :member
          post :forum_comment_dislikes, :on => :member
          post :forum_comment_abuse, :on => :member
          post :check_sha, :on => :collection
        end

        post :invite, :on => :member
        get :members, :on => :member
        #delete :member, :on => :member

      end
      delete 'circles/:circle_id/member/:id', to: 'circles#activate_deactivate_member'
      post 'circles/:circle_id/member/:id', to: 'circles#activate_deactivate_member'
      resources :notifications do
        post :reset_notification_count, :on => :collection
        post :get_notification_count, :on => :collection
      end

      resources :users do
        get :basic_info, :on => :collection
        get :subscribe, :on => :collection
        get :get_subscribed_healthcoach, :on => :collection
        get :circle_feeds, :on => :member
        post :update_profile, :on => :collection
        post :user_update, :on => :collection
        post :change_password, :on => :collection
        post :healthcoach_state, :on => :collection
        post :change_subscription, :on => :collection
        post :subscription_date, :on => :collection
        post :activity, :on => :collection
        post :change_healthcoach, :on => :collection
        post :healthcoach_update, :on => :collection
        post :forum_countreset, :on => :collection
        get :healthcoaches_list, :on => :collection
        get :specific_healthcoach, :on => :collection
        get :check_user_subscription, on: :collection
        get :membership_history_list, on: :collection
        get :get_recipient_list, on: :collection
        get :therapiests_health_coaches_list, :on => :collection
        post :update_user, :on => :collection
        post :update_user_healthcoach, on: :collection
        resources :goal_settings
        resources :selfreports do
          post :update_report, :on => :collection

        end
        resources :journals
        resources :moneyjars
        resources :reports
      end
      resources :verification_codes
      resources :journal_questions
      resources :libraries
      resource :user_device_data
    end
  end

  #APP
  # devise_for :users
  devise_for :users, :controllers => { :invitations => 'users/invitations', :passwords => "users/passwords" }, :skip => [:registrations]
  # root 'dashboard#index'
  devise_scope :user do
    authenticated :user do
      root 'dashboard#index', as: :authenticated_root
    end

    unauthenticated do
      root 'devise/sessions#new', as: :unauthenticated_root
    end
  end
  resources :dashboard, only: :index do
    collection do
      get :calendar
      get :refresh_wall
      get :refresh_forum
    end
  end

  get "dashboard/refresh_inbox" => "dashboard#refresh_inbox", as: "refresh_inbox"
  resources :users do
    put :set_status, :on => :member
    post :change_status, :on => :member
    post :healthcoach_status, :on => :member
    get :basic_info, :on => :member
    get :user_details, :on => :member
    get :set_profile, :on => :collection
    get :set_healthcoach, :on => :collection
    get :set_accountactivation, :on => :collection
    get :set_accountactivation_es, :on => :collection
    get :account_activation, :on => :collection
    post :update_password, on: :collection
    get :set_activationadmin, :on => :collection
    get :userdetails_get, :on => :collection
    post :userdetails_insert, :on => :member
    get :edit_profile, :on => :collection
    get :show_profile, :on => :collection
    post :update_profile, :on => :collection
    get :journals, :on => :member
    get :report, :on => :member
    get :pains, :on => :member
    get :depressions, :on => :member
    get :weight_logs, :on => :member
    get :therapists, :on => :member
    get :payments, :on => :member
    post :createtherapist, :on => :member
    get :audits_session, :on => :member
    get :creditcard, :on => :member
    post :creditupdate, :on => :member
    post :payments_edit, :on => :member
    get :meetings_details, on: :member
  end
  resources :healthcoach do
    put :set_status, :on => :member
    post :change_status, :on => :member
    post :healthcoach_status, :on => :member
    get :basic_info, :on => :member
    get :members, :on => :member
    get :member_audit, :on => :member
    get :user_details, :on => :member
    get :set_profile, :on => :collection
    get :set_healthcoach, :on => :collection
    get :set_accountactivation, :on => :collection
    get :edit_profile, :on => :collection
    get :show_profile, :on => :collection
    post :update_profile, :on => :collection
    get :weight_logs, :on => :member
    post :editadmin, :on => :member
  end
  resources :circles do
    resources :walls do
      get :add_high_five, :on => :member
      post :comments, :on => :member
    end
    get :members, :on => :member
  end
  resource :mailbox, :controller => 'mailbox' do
    get :inbox, :on => :collection
    get :abuse, :on => :collection
    get :abuse_action, :on => :collection
    get :abuse_actions, :on => :collection
    get :deleteforum, :on => :collection
  end

  resources :mobile_apps, only: :show do
    member do
      get :edit_meeting
      put :update_meeting
    end

    collection do
      get :my_meetings
      post :create_meetng
      get :meeting_slots
      get :calendar
      get :meeting_history
      get :journal_chart
    end
  end

  get 'confirm_meeting_attendee/:token' => 'meetings#confirm_meeting_attendee', as: :confirm_meeting_attendee

  resources :meetings, only: [:create, :update, :destroy] do
    member do
      get :chime_call
      get :meeting_notes
      get :leave_meeting
      get :edit_meeting
      get :update_actual_start_time
    end

    collection do
      post :chime_event
    end
  end

  resources :forums do
    get :abuses, :on => :member
    get :abuse, :on => :member
    post :comments, :on => :member
    post :createforum, :on => :member
    get :addhighfive, :on => :member
    get :add_dislike, :on => :member
    get :add_abuse, :on => :member
    get :addhighfive_comment, :on => :member
    get :add_dislike_comment, :on => :member
    get :add_abuse_comment, :on => :member
    get :abuse_action, :on => :collection
  end

  resources :reports do
    get :goal, :on => :member
    get :module, :on => :member
    get :daily_usage, :on => :member
    get :cig_counter_data, :on => :member
    get :wall, :on => :member
    get :journal, :on => :member
    post :download, :on => :collection, format: "xlsx"
    get :pains, :on => :member
    get :depressions, :on => :member
    get :weight_logs, :on => :member
    get :audit, :on => :member
    get :therapists, :on => :member
    post :createtherapist, :on => :member
  end
  resources :admin
end
