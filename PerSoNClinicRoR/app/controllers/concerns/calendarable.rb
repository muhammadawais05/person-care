module Calendarable
  extend ActiveSupport::Concern

  def setup_calendar
      @current_user_id = current_user.id
      @current_date = calendar_current_date
      @calender_type = params[:calender_type] || "day"
      @mobile_app = params[:mobile_app] || false
      @meetings = load_meetings
   end

  protected

   def calendar_current_date
      params[:current_date]&.to_datetime || Time.now
   end

   def load_meetings
      meetings = current_user.is_superadmin ? Meeting.all : current_user.meetings

      case @calender_type
         when "day"
            meetings.limit_day(@current_date)
         when "month"
            meetings.limit_month(@current_date)
         end
   end
end
