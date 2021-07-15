$(document).on('click', '.shift', function(event) {
  let elm = $(event.target)
  $('.shift').removeClass('selected')
  elm.addClass('selected')

  let startTime = elm.data().start
  let endTime = elm.data().end

  $('#startTime').val(startTime)
  $('#endTime').val(endTime)
})

$( document ).ajaxSuccess(function( event, xhr, settings ) {
    if( settings.url === "/meetings")
      location.reload();
})
