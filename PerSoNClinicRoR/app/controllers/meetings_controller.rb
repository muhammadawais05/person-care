class MeetingsController < ApplicationController
  before_action :setup_calendar, only: :create

  def initialize
    @isEdit = false
  end
  def create
    ActiveRecord::Base.transaction do
      meeting = current_user.scheduled_meetings.create(create_params)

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

    puts "here\n"*10
    puts update_params.inspect

    puts "here\n"*10


    if meeting and meeting.update(update_params)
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

    def meetingNote_params
      {
        meeting_note: params[:meeting][:meeting_note]
      }
    end
end
