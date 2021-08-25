module Calendarable
  extend ActiveSupport::Concern

  def setup_calendar
    @current_user_id = current_user.id
    @current_date = calendar_current_date
    @calender_type = params[:calender_type] || "day"
    @mobile_app = params[:mobile_app] || false
    @meetings = load_meetings

  end

  def setup_meeting_details
    @user = params[:id] ? User.find(params[:id]) : current_user
    @meetings = @user.meetings
                     .where.not(actual_end_time: nil, actual_start_time: nil)
                     .order(actual_start_time: :desc)

    @total_pages = (@meetings.count / 10).round
    @page = params[:page] ? params[:page].to_i : 1
    @meetings = @meetings.paginate(page: @page, per_page: 10)
  end

  protected

   def calendar_current_date
      Time.zone.parse(params[:current_date]&.to_datetime.to_s) || Time.now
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
