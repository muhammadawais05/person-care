class MobileAppsController < ApplicationController
  layout 'ios-app'

  def my_meetings
    @calendar_date = params[:date] || DateTime.now
    @calender_type = params[:calender_type] || "day"
    @meetings = current_user.meetings.includes(:users)
    @current_user_id = current_user.id
  end

  def show
    @meeting = current_user.meetings.find_by_id(params[:id])
    @current_user_id = current_user.id
  end
end
