$(document).on 'click', '.day', (e) ->
  console.log(e.target)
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
  $('.time').datetimepicker({format: 'LT'})
  $('.date').datetimepicker({
      viewMode: 'years',
      format: 'MM.DD.YYYY'
  });

  $('#addNoteForm').on 'ajax:success', (event, data, status, xhr) ->
    console.log(event)
    console.log("Form sub")

  $('#addNoteForm').on 'ajax:error', (event, data, status, xhr) ->
    console.log(event)
    console.log("Form sub")

# $( document ).ajaxSuccess ( event, xhr, settings ) ->
#   console.log(settings.url)
#   if settings.url.match(/\/meetings\/\d*/g)
#     console.log(event)
#     console.log(xhr)
#     console.log(settings)

