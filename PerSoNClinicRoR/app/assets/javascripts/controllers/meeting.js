
// function showApplicationUserName(attendee) {
//   return `${attendee.Attendee.ApplicationMetadata.User.name} (${attendee.Attendee.AttendeeId})`;
// }

// let meeting;
// let attendee;
// let attendeeResourcesPath;
// let audioOutputElement;
// let logger;
// let deviceController;
// let configuration;
// let meetingSession;

// function intitChime() {
//   meeting = JSON.parse($("#meeting").attr('meeting-data'));
//   attendee = JSON.parse($("#attendee").attr('attendee-data'));
//   //attendeeResourcesPath = $('#attendee-resources-path').attr('attendee-resources-path-data');
//   audioOutputElement = $('#audio');

//   logger = new ChimeSDK.ConsoleLogger('ChimeMeetingLogs', ChimeSDK.LogLevel.INFO);
//   deviceController = new ChimeSDK.DefaultDeviceController(logger);
//   configuration = new ChimeSDK.MeetingSessionConfiguration(meeting, attendee);
//   meetingSession = new ChimeSDK.DefaultMeetingSession(configuration, logger, deviceController);
// }

// async function join() {
//   try {
//     const audioInputDevices = await meetingSession.audioVideo.listAudioInputDevices();
//     const audioOutputDevices = await meetingSession.audioVideo.listAudioOutputDevices();
//     await meetingSession.audioVideo.chooseAudioInputDevice(audioInputDevices[0].deviceId);
//     await meetingSession.audioVideo.chooseAudioOutputDevice(audioOutputDevices[0].deviceId);
//   } catch (error) {

//     console.log(error);
//   }
//   meetingSession.audioVideo.bindAudioElement(audioOutputElement);
//   meetingSession.audioVideo.start();
//   $("#meeting-status").innerHTML = '<p>Meeting : Online <input type="button" value="Leave a meeting" onclick="leave()"></p><div id="audio-status"></div>';
//   $("#audio-status").innerHTML = '<p>Audio : Active <input type="button" value="Mute" onclick="mute()"></p>';
//   $("#attendee-status").innerHTML = '<strong>Present Attendees</strong>';
//   parepareAttendeeStatus();
// }

// function leave() {
//   meetingSession.audioVideo.stop();
//   $("#meeting-status").innerHTML = '<p>Meeting : Offline <input type="button" value="Join a meeting" onclick="join()">';
//   $("#attendee-status").innerHTML = '';
// }

// function mute() {
//   meetingSession.audioVideo.realtimeMuteLocalAudio();
//   $("#audio-status").innerHTML = '<p>Audio : Muted <input type="button" value="Unmute" onclick="unmute()"></p>';
// }

// function unmute() {
//   const unmuted = meetingSession.audioVideo.realtimeUnmuteLocalAudio();
//   if (unmuted) {
//     $("#audio-status").innerHTML = '<p>Audio : Active <input type="button" value="Mute" onclick="mute()"></p>';
//   } else {
//     console.log('You cannot unmute yourself');
//   }
// }

// function parepareAttendeeStatus() {
//   const presentAttendeeMap = {};
//   const callback = (presentAttendeeId, present) => {
//     if (present) {
//       presentAttendeeMap[presentAttendeeId] = attendee;
//       updateAttendeeStatus(presentAttendeeMap);
//     } else {
//       delete presentAttendeeMap[presentAttendeeId]
//       updateAttendeeStatus(presentAttendeeMap);
//     }
//   };
//   meetingSession.audioVideo.realtimeSubscribeToAttendeeIdPresence(callback);
// }

// function updateAttendeeStatus(presentAttendeeMap) {
//   presentAttendees = "<strong>Present Attendees</strong><ul>";
//   Object.values(presentAttendeeMap).forEach(attendee => {
//     presentAttendees = presentAttendees + `<li>${showApplicationUserName(attendee)}</li>`
//   });
//   presentAttendees = presentAttendees + '</ul>'
//   $("#attendee-status").innerHTML = presentAttendees;
// }
