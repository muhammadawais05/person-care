class MeetingsController < ApplicationController
  before_action :setup_calendar, only: :create

  def create
    ActiveRecord::Base.transaction do
      meeting = current_user.scheduled_meetings.create(create_params)
      JSON.parse(params[:meeting][:user_ids]).each do |id|
        meeting.meeting_attendees.create(user_id: id)
      end
    end
  end

  def chime_call
    @meeting = Meeting.find(params[:id])
    @meeting.create_chime_meeting
    @current_user_id = current_user.id
  end

  private
    def create_params
      {
        start_time: "#{params[:meeting][:date]} #{params[:meeting][:start_time]}",
        end_time: "#{params[:meeting][:date]} #{params[:meeting][:end_time]}"
      }
    end
end
