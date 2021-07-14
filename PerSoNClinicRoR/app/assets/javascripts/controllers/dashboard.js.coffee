accessToken = null;

setAccessToken = (token) ->
  if token
    accessToken = token
    anchorTags = $('a')

    anchorTags.each (index) ->
      elm = anchorTags[index]
      elm.href = elm.href + "?access_token=" + token

$(document).on 'click', '.day', (e) ->
  elm = $(e.target)
  day = elm.text()
  date = elm.closest('#calendarWrap').find('.date-heading').text()

  $('#currentDate').text(day + ' '  + date)
  $('#meetingDate').val(day + ' '  + date)
  $('#addMeetingModal').modal('show')

$(document).on 'click', '.meeting-modal-user', (e) ->
  value = [$(e.currentTarget).data('user-id')]
  $('#attendeeIds').val(JSON.stringify(value))
  $('.patient-list .meeting-modal-user i').addClass('hide')
  $(e.currentTarget).find('.fa-check').removeClass('hide')

onTimechange = (evt) ->
  now = new Date();
  hour = evt.hour
  if hour != undefined
    if hour.length == 1
      hour = '0' + hour
  else
    hour = now.getHours()
    if hour.length == 1
      hour = '0' + hour
  value = (hour or '00') + ':' + (evt.minute or '00')
  evt.element.value = value

$(document).on 'turbolinks:load',  ->
  if accessToken
    setAccessToken(accessToken)

  $('.time').datetimepicker({format: 'LT'})
  $('.date').datetimepicker({
      viewMode: 'years',
      format: 'DD MMM, YYYY'
  });

  $(document).on 'ajax:success', '#addNoteForm', () ->
    location.reload();

  $(document).on 'ajax:success', '#editMeetingForm', () ->
    location.reload();

  $(document).on 'ajax:success', '#editMobileMeetingForm', (event) ->
    window.location = $(event.target).data().redirect + "?access_token=" + accessToken
