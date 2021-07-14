class MobileAppsController < ApplicationController # Api::V1::BaseController
  layout 'ios-app'

  def my_meetings
    @current_date = params[:date] || DateTime.now
    @calender_type = params[:calender_type] || "day"

    @meetings = current_user.meetings.includes(:users).limit_month(@current_date)
    @today = current_user.meetings.includes(:users).limit_day(@current_date)

    @current_user = current_user
    @shifts = ShiftService.new(@today.pluck(:start_time, :end_time))

    @health_coach = current_user.healthcoach_user
  end

  def edit_meeting
    @meeting = current_user.meetings.find_by_id(params[:id])
    @current_user_id = current_user.id
  end

  def show
    @meeting = current_user.meetings.find_by_id(params[:id])
    @meeting.create_chime_meeting
    @current_user_id = current_user.id
  end
end
