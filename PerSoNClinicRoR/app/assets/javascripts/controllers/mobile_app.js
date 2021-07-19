$(document).on('click', '.shift', function(event) {
  let elm = $(event.target)
  $('.shift').removeClass('selected')
  elm.addClass('selected')

  let startTime = elm.data().start
  let endTime = elm.data().end

  $('#startTime').val(startTime)
  $('#endTime').val(endTime)

  $('.my-meetings-form-error').css('display', 'none');
})

$(document).on('click', '.meeting-submit-button', function(e) {
  if(!$('.shift').hasClass('selected')) {
    e.preventDefault();
    $('.my-meetings-form-error').text("Please select a slot");
    $('.my-meetings-form-error').css('display', 'block');
  }
})

$( document ).ajaxSuccess(function( event, xhr, settings ) {
    if( settings.url === "/meetings")
      location.reload();
})


