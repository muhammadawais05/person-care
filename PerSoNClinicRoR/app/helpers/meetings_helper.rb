module MeetingsHelper

  def get_meeting_data(meeting, current_user_id)
    {
      Meeting: meeting.meeting_details["Meeting"],
      Attendee: meeting.chime_attendee(current_user_id)["Attendee"]
    }.to_json
  end
end
