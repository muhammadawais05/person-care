var onTimechange;

$(document).on('click', '.day', function(e) {
  var date, day, elm;
  elm = $(e.target);
  day = elm.text();
  date = elm.closest('#calendarWrap').find('.date-heading').text();
  $('#currentDate').text(day + ' ' + date);
  $('#meetingDate').val(day + ' ' + date);
  $('#addMeetingModal').modal('show');
});

$(document).on('click', '.meeting-modal-user', function(e) {
  var value;
  value = [$(e.currentTarget).data('user-id')];
  $('#attendeeIds').val(JSON.stringify(value));
  $('.patient-list .meeting-modal-user i').addClass('hide');
  $(e.currentTarget).find('.fa-check').removeClass('hide');
});

onTimechange = function(evt) {
  var hour, now, value;
  now = new Date();
  hour = evt.hour;
  if (hour !== void 0) {
    if (hour.length === 1) {
      hour = '0' + hour;
    }
  } else {
    hour = now.getHours();
    if (hour.length === 1) {
      hour = '0' + hour;
    }
  }
  value = (hour || '00') + ':' + (evt.minute || '00');
  evt.element.value = value;
};

$(document).on('turbolinks:load', function() {
  if (window.accessToken) {
    setAccessToken(accessToken);
  }

  $('.time').datetimepicker({
    format: 'LT'
  });

  $('.date').datetimepicker({
    viewMode: 'years',
    format: 'DD MMM, YYYY'
  });

  $(document).on('ajax:success', '#addNoteForm', function() {
    location.reload();
  });

  $(document).on('ajax:success', '#createMeetingForm', function() {
    location.reload();
  });

  $(document).on('ajax:success', '#editMeetingForm', function() {
    location.reload();
  });

  $(document).on('ajax:success', '#editMobileMeetingForm', function(event) {
    window.location = $(event.target).data().redirect + "?access_token=" + accessToken;
  });
});
