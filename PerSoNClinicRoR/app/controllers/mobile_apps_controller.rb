class MobileAppsController < Api::V1::BaseController
  layout 'ios-app'

  before_action :load_data, only: [:my_meetings, :meeting_slots]
  before_action :setup_calendar, only: :calendar
  before_action :setup_meeting_details, only: :meeting_history

  def create_meetng
    if Meeting.limit_create(JSON.parse(params[:meeting][:user_ids])) >= 3
      flash[:error] = "Can't schedule meeting, this user has already three meetings scheduled in this month!"
    else
      ActiveRecord::Base.transaction do
        meeting = current_user.scheduled_meetings.create(create_params)

        users_params.each do |id|
          meeting.meeting_attendees.create(user_id: id)
        end
      end
      flash[:success] = "Meeting created, and verification email has been sent to user!"
    end
  end

  def update_meeting
    meeting = current_user.meetings.find_by_id(params[:id])
    if meeting and meeting.update(update_params)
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
    @meeting = current_user.meetings.find_by_id(params[:id])
    message = validate_meeting

    if message
      render_error message
    else
      @meeting.create_chime_meeting
      data = {
        Meeting: @meeting.meeting_details["Meeting"],
        Attendee: @meeting.chime_attendee(current_user.id)["Attendee"],
        AttendeesAvatars: @meeting.attendees_avatar(current_user.id),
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

  def journal_chart
    @date = params[:last] == 'false' ? 30.days.ago : 10.days.ago
    @questions = JournalQuestion.all
    @current_user_id = current_user.id
    @last = params[:last].nil? || params[:last] == 'true'
  end

  private
  def validate_meeting
    message = nil
    if @meeting.nil?
      message = "Sorry! we were unable to find this meeting"

    elsif !@meeting.confirmed?
      message = "Unable to call! Meeting not confirmed"

    elsif (@meeting.end_time + 5.hours) < Meeting.current_time_as_utc
      message = "Meeting time has ended please schedule a new one"

    elsif (@meeting.start_time - 15.minutes) > Meeting.current_time_as_utc
      message = "You can only start this meeting 15 minutes before start time"
    end
    message
  end

  def load_data
    @current_date = params[:current_date]&.to_datetime || DateTime.now
    @today_date = params[:current_date] ? params[:current_date].to_date.to_s : Date.today.to_s
    @calender_type = params[:calender_type] || "day"

    @health_coach = current_user.healthcoach_user || current_user

    @today = current_user.meetings.includes(:users).limit_day(@current_date)

    @current_user = current_user
    @shifts = ShiftService.new(@health_coach.meetings.limit_day(@current_date).pluck(:start_time, :end_time))
    @meetings = [ Meeting.new(start_time: @current_date) ]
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
