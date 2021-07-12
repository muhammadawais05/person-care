class MeetingsController < ApplicationController
  before_action :setup_calendar, only: :create

  def create
    ActiveRecord::Base.transaction do
      meeting = current_user.scheduled_meetings.create(create_params)

      users_params.each do |id|
        meeting.meeting_attendees.create(user_id: id)
      end
    end
  end

  def chime_call
    @meeting = Meeting.find(params[:id])
    @meeting.create_chime_meeting
    @current_user = current_user
  end

  def update
    meeting = current_user.meetings.find_by_id(params[:id])

    if meeting
      meeting.update(create_params)

    else

    end
  end

  def confirm_meeting_attendee
    puts "here\n"*10
    puts params.inspect
    puts "here\n"*10
  end

  private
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
        change_reason: params[:meeting][:change_reason]
      }
    end
end
