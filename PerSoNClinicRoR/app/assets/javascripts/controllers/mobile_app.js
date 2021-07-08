$(document).on('click', '.shift', function(event) {
  let elm = $(event.target)
  $('.shift').removeClass('selected')
  elm.addClass('selected')

  let times = elm.html().split(" - ");
  let startTime = moment( moment().format("YYYY-MM-DD") + " " + times[0] ).format("YYYY-MM-DD H:M")
  let endTime = moment( moment().format("YYYY-MM-DD") + " " + times[1] ).format("YYYY-MM-DD H:M")

  $('#startTime').val(startTime)
  $('#endTime').val(endTime)
})

$( document ).ajaxSuccess(function( event, xhr, settings ) {
    if( settings.url === "/meetings")
      location.reload();
})
