class MeetingsController < ApplicationController
  before_action :respond_for_superadmin, except: :chime_event
  before_action :setup_calendar, only: :create

  skip_before_action :verify_authenticity_token, only: [:confirm_meeting_attendee, :chime_event]
  skip_before_action :authenticate_user!, only: :chime_event
  skip_before_action :check_admin_user, only: :chime_event
  skip_before_action :doorkeeper_unauthorized_render_options, only: :chime_event
  layout "simple", only: :confirm_meeting_attendee

  def create
    if Time.zone.today > params[:meeting][:date].to_date
      flash[:error] = "Can't create meeting, date has passed!"
    elsif Meeting.check_meeting_scheduled_count(JSON.parse(params[:meeting][:user_ids]))
      flash[:error] = "Can't schedule meeting, this user has already three meetings scheduled in this month!"
    else
      ActiveRecord::Base.transaction do
        meeting = current_user.scheduled_meetings.new(create_params)

        users_params.each do |id|
          meeting.meeting_attendees.create(user_id: id)
        end if meeting.save
      end
      flash[:success] = "Meeting created, and verification email has been sent to user!"
    end
    redirect_to controller: 'dashboard', action: 'index', current_date: params[:meeting][:date]
  end

  def meeting_notes
    @meeting = current_user.meetings.find(params[:id])
    @current_user_id = current_user.id
    @meeting.actual_end_time = Time.now
    @meeting.duration = ((@meeting.actual_end_time - @meeting.actual_start_time)  / 1.hour).round(2)
    @meeting.save
    if current_user.is_admin
      MailNotifier.send_meeting_details(@meeting).deliver_now
    else
      return head :ok
    end
  end

  def leave_meeting
    @message = "Can't call, you already have a 40 minutes meeting session!"
    if(params[:meetingEndSoonMessage])
      @message = "Meeting will end soon"
    end
  end

  def update_actual_start_time
    @meeting = current_user.meetings.find(params[:id])
    if @meeting.actual_start_time.nil?
      @meeting.actual_start_time = Time.now
      @meeting.save
    end
    head :ok
  end

  def edit_meeting
    @meeting = current_user.meetings.find(params[:id])
    if @meeting.start_time.to_date < Date.today
      @message = "Meeting time has ended, you can't edit this meeting"
    else
      @current_user_id = current_user.id
    end
  end

  def chime_call
    @current_user = current_user
    @meeting = current_user.meetings.find_by_id(params[:id])
    @message = nil

    if @meeting.nil?
      @message = "Sorry! we were unable to find this meeting"

    elsif !@meeting.confirmed?
      @message = "Unable to call! Meeting not confirmed"

    elsif (@meeting.end_time + 5.hours) < Meeting.current_time_as_utc
      @message = "Meeting time has ended please schedule a new one"

    elsif (@meeting.start_time - 15.minutes) > Meeting.current_time_as_utc
      @message = "You can only start this meeting 15 minutes before start time"

    else
      @meeting.create_chime_meeting
    end
  end

  def update
    meeting = current_user.meetings.find_by_id(params[:id])

    if meeting and meeting.update(update_params)
      head :ok

    else
      render json: { message: meeting.errors.full_messages.first }, status: 422
    end
  end

  def confirm_meeting_attendee
    meeting = MeetingAttendee.where(confirmation_token: params[:token])
                             .where.not(confirmation_token: nil).first
    @confirmed = meeting and meeting.update(confirmed_at: Time.now, confirmation_token: nil)
  end

  def destroy
    meeting = current_user.scheduled_meetings.find_by_id(params[:id])
    if meeting
      meeting.destroy
    end

    redirect_to dashboard_index_path
  end

  def chime_event
    ChimeEventService.handle_meeting_event(params)
    head :ok
  end

  private
    def respond_for_superadmin
      if current_user.is_superadmin
        return render json: { message: "You do not have permission to perform this action" }, status: 422
      end
    end

    def users_params
      if params[:meeting][:user_ids].class == Array
        params[:meeting][:user_ids]
      else
        JSON.parse(params[:meeting][:user_ids])
      end
    end

    def create_params
      {
        start_time: "#{params[:meeting][:date]} #{params[:meeting][:start_time]}",
        end_time: "#{params[:meeting][:date]} #{params[:meeting][:end_time]}",
      }
    end

    def update_params
      meeting_params = params.require(:meeting).permit(:meeting_note, :change_reason)

      if params[:meeting][:date].present?
        if params[:meeting][:start_time].present?
          meeting_params = meeting_params.merge({start_time: "#{params[:meeting][:date]} #{params[:meeting][:start_time]}"})
        end
        if params[:meeting][:end_time].present?
         meeting_params = meeting_params.merge({end_time: "#{params[:meeting][:date]} #{params[:meeting][:end_time]}"})
        end
      end

      meeting_params
    end
end
