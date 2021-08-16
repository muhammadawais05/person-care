class ChimeEventService
  RELEVENT_EVENTS = ["chime:MeetingStarted", "chime:MeetingEnded", "chime:AttendeeAuthorized", "chime:AttendeeLeft"]

  def self.handle_meeting_event params
    return unless self.is_event_relevent?(params["detail"]["eventType"])
    new(params).update_meeting
  end

  def initialize(params)
    @params = params
    @meeting = Meeting.includes(:meeting_attendees)
                      .where("meeting_details -> 'Meeting' ->> 'MeetingId' = ?", params["detail"]["meetingId"])
                      .first
  end

  def update_meeting
    return unless @meeting

    case @params["detail"]["eventType"]
    when "chime:MeetingStarted"
      @meeting.update(actual_start_time: Time.now)

    when "chime:AttendeeAuthorized"
      update_attendee @params["detail"]["attendeeId"], "Joined"

    when "chime:MeetingEnded"
      update_end_time if @meeting.actual_end_time.nil?

    when "chime:AttendeeLeft"
      update_attendee @params["detail"]["attendeeId"], "Left"
      update_end_time if @meeting.all_attendees_left?
    end
  end

  private
    def self.is_event_relevent? event
      RELEVENT_EVENTS.include? event
    end

    def update_end_time
      @meeting.actual_end_time = Time.now
      @meeting.actual_start_time ||= @meeting.start_time

      if @meeting.meeting_happended?
        @meeting.duration = ((@meeting.actual_end_time - @meeting.actual_start_time) / 1.hour).round(2)
      end

      @meeting.save
    end

    def update_attendee attendeeId, state
      if @meeting.scheduler_details["Attendee"]["AttendeeId"] == attendeeId
        @meeting.scheduler_details["Attendee"][state] = true
        @meeting.save

      else
        attendee = @meeting.meeting_attendees.where("attendee_details -> 'Attendee' ->> 'AttendeeId' = ?", attendeeId).first
        if attendee
          attendee.attendee_details["Attendee"][state] = true
          attendee.save
        end
      end
    end
end
