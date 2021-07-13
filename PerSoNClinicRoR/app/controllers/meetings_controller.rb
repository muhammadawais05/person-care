class MeetingsController < ApplicationController
  before_action :setup_calendar, only: :create

  def initialize
    @isEdit = false
  end
  def create
    ActiveRecord::Base.transaction do
      meeting = current_user.scheduled_meetings.create(meeting_params)

      users_params.each do |id|
        meeting.meeting_attendees.create(user_id: id)
      end
    end
  end

  def meeting_notes
    @meeting = Meeting.find(params[:id])
    @current_user_id = current_user.id

    return head :ok unless current_user.is_admin
  end


  def chime_call
    @meeting = Meeting.find(params[:id])
    @meeting.create_chime_meeting
    @current_user = current_user
  end

  def update
    meeting = current_user.meetings.find_by_id(params[:id])

    if meeting
      meeting.update(meeting_params)
      head :ok

    else
      render json: { message: meeting.errors.full_messages.first }, status: 422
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

    def meeting_params
      params.require(:meeting).permit(:meeting_note, :change_reason).merge({
        start_time: "#{params[:meeting][:date]} #{params[:meeting][:start_time]}",
        end_time: "#{params[:meeting][:date]} #{params[:meeting][:end_time]}",
      })
    end

    def meetingNote_params
      {
        meeting_note: params[:meeting][:meeting_note]
      }
    end
end
