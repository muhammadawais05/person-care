class MobileAppsController < ApplicationController #Api::V1::BaseController
  layout 'ios-app'

  before_action :load_data, only: [:my_meetings, :meeting_slots]
  before_action :setup_calendar, only: :calendar
  before_action :setup_meeting_details, only: :meeting_history

  def create_meetng
    ActiveRecord::Base.transaction do
      meeting = current_user.scheduled_meetings.create(create_params)

      users_params.each do |id|
        meeting.meeting_attendees.create(user_id: id)
      end
    end
    flash[:success] = "Meeting created, and verification email has been sent to user!"
  end

  def update_meeting
    meeting = current_user.meetings.find_by_id(params[:id])
    if !current_user.id == meeting.scheduler_id
      @message = "Sorry! You're not allowed to edit this meeting"
    elsif meeting and meeting.update(update_params)
      head :ok
    else
      render json: { message: meeting.errors.full_messages.first }, status: 422
    end
  end

  def my_meetings
  end

  def meeting_slots
  end

  def meeting_history
  end

  def calendar
    render 'dashboard/calendar'
  end

  def edit_meeting
    @meeting = current_user.meetings.find_by_id(params[:id])
    @current_user_id = current_user.id
  end

  def show
    meeting = current_user.meetings.find_by_id(params[:id])

    if meeting.nil?
      render_error "Sorry! we were unable to find this meeting"

    elsif !meeting.confirmed?
      render_error "Unable to call! Meeting not confirmed"

    elsif (meeting.end_time + 5.hours) < Meeting.current_time_as_utc
      render_error "Meeting time has ended please schedule a new one"

    elsif (meeting.start_time - 15.minutes) > Meeting.current_time_as_utc
      render_error "You can only start this meeting 15 minutes before start time"

    else
      meeting.create_chime_meeting

      data = {
        Meeting: meeting.meeting_details["Meeting"],
        Attendee: meeting.chime_attendee(current_user.id)["Attendee"],
        current_user_avatar: current_user.avatar.url
      }
      render json: { status: "success", code: 200, meta: nil, data: data }
    end
  end

  def confirm_meeting_attendee
    meeting = MeetingAttendee.where(confirmation_token: params[:token])
                             .where.not(confirmation_token: nil).first
    @confirmed = meeting and meeting.update(confirmed_at: Time.now, confirmation_token: nil)
  end

  private
    def load_data
      @current_date = params[:date]&.to_datetime || DateTime.now
      @calender_type = params[:calender_type] || "day"

      @health_coach = current_user.healthcoach_user || current_user
      @today = current_user.meetings.includes(:users).limit_day(@current_date)

      @current_user = current_user
      @shifts = ShiftService.new(@health_coach.meetings.limit_day(@current_date).pluck(:start_time, :end_time))
    end

    def render_error message
      render json: { status: "failed", code: 400, message: message }
    end

    def users_params
      if params[:meeting][:user_ids].class == Array
        params[:meeting][:user_ids]
      else
        JSON.parse(params[:meeting][:user_ids])
      end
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

    def create_params
      {
        start_time: "#{params[:meeting][:date]} #{params[:meeting][:start_time]}",
        end_time: "#{params[:meeting][:date]} #{params[:meeting][:end_time]}",
      }
    end
end
