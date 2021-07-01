class ChimeService
  require 'aws-sdk-chime'

  PREFIX = "person-clinic"
  MEDIA_REGION = 'us-east-1'

  def initialize(meeting)
    @meeting = meeting
    @client = Aws::Chime::Client.new(region: MEDIA_REGION)
  end

  def is_meeting_active?
    begin
      @client.get_meeting({meeting_id: @meeting.meeting_details["Meeting"]["MeetingId"]})
      return true

    rescue Aws::Chime::Errors::NotFoundException => e
      return false
    end
  end

  def create_meeting
    resp = @client.create_meeting({
      client_request_token: "#{PREFIX}#{@meeting.id}",
      external_meeting_id: "#{PREFIX}enternal#{@meeting.id}",
      meeting_host_id: "meetingHost#{@meeting.scheduler.id}",
      media_region: MEDIA_REGION,
      tags: tags,
      notifications_configuration: notifications_configuration
    })

    @meeting.update(meeting_details: meeting_as_json(resp.meeting), meeting_created_at: DateTime.now)
    create_schduler_details(resp.meeting.meeting_id)
    create_attendees(resp.meeting.meeting_id)
  end

  private
    def create_schduler_details(meeting_id)
      resp = @client.create_attendee({
        meeting_id: meeting_id,
        external_user_id: "#{PREFIX}enternal#{@meeting.scheduler.id}",
        tags: tags
      })
      @meeting.update(scheduler_details: attendee_as_json(resp.attendee, @meeting.scheduler))
    end

    def create_attendees(meeting_id)
      @meeting.meeting_attendees.each do |meeting_attendee|
        resp = @client.create_attendee({
          meeting_id: meeting_id,
          external_user_id: "#{PREFIX}enternal#{meeting_attendee.user.id}",
          tags: tags
        })
        puts meeting_attendee.id
        meeting_attendee.update(attendee_details: attendee_as_json(resp.attendee, meeting_attendee.user))
      end
    end

    def meeting_as_json(meeting)
      return {} unless meeting.is_a?(Aws::Chime::Types::Meeting)
      {
        "Meeting": {
          "ApplicationMetadata": {
            "MeetingType": "PrivateRoom"
          },
          "MeetingId": meeting.meeting_id,
          "ExternalMeetingId": meeting.external_meeting_id,
          "MediaPlacement": {
            "AudioHostUrl": meeting.media_placement.audio_host_url,
            "AudioFallbackUrl": meeting.media_placement.audio_fallback_url,
            "ScreenDataUrl": meeting.media_placement.screen_data_url,
            "ScreenSharingUrl": meeting.media_placement.screen_sharing_url,
            "ScreenViewingUrl": meeting.media_placement.screen_viewing_url,
            "SignalingUrl": meeting.media_placement.signaling_url,
            "TurnControlUrl": meeting.media_placement.turn_control_url
          },
          "MediaRegion": meeting.media_region
        }
      }
    end

    def attendee_as_json(attendee, user)
      return {} unless attendee.is_a?(Aws::Chime::Types::Attendee)
      {
        "Attendee": {
          "ApplicationMetadata": {
            "AttendeeType": "User",
            "User": user
          },
          "ExternalUserId": attendee.external_user_id,
          "AttendeeId": attendee.attendee_id,
          "JoinToken": attendee.join_token
        }
      }
    end

    def tags
      [
        {
          key: "Application",
          value: PREFIX
        },
        {
          key: "Environment",
          value: Rails.env
        }
      ]
    end

    def notifications_configuration
      {}
    end
end
