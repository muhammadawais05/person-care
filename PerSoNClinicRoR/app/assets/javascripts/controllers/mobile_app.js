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

$(document).on('click', '.day', function(e) {
  if ($('#spinnerContainer').attr('data-mobile-view')) {
    $('.day').removeClass('has-events');
    var elm;
    elm = $(e.target);

    var elm_tagname = $(e.target).prop('tagName');

    if(elm_tagname == 'DIV') {
      elm.parent().addClass('has-events');
    }

    elm_value = elm.text();

    var selected_date = elm_value +' '+ $('.date-heading').text();

    $.ajax({
      type: "GET",
      beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
      url: "/mobile_apps/meeting_slots",
      data: { date: selected_date, calender_type: "day" }
    })
  }
});

$(document).on('click','.mobile-view-reschedule',function(e) {

  var reason_text = $('.mobile-view-reason-text').val();

  var mobile_edit_start_time = $('.mobile-edit-modal-start-time').val();
  var mobile_edit_end_time = $('.mobile-edit-modal-end-time').val();

  var start_t = moment(mobile_edit_start_time, 'hh:mm:aa')
  var end_t = moment(mobile_edit_end_time, 'hh:mm:aa')

  if(reason_text.trim() == '') {
    e.preventDefault();
    $('.mobile-edit-modal-form-error').text("Reason can't be blank");
    $('.mobile-edit-modal-form-error').css('display', 'block');
  } else if(start_t.isAfter(end_t)) {
    e.preventDefault();
    $('.mobile-edit-modal-form-error').text("Invalid start/end time");
    $('.mobile-edit-modal-form-error').css('display', 'block');
  } else {
    $('.mobile-edit-modal-form-error').css('display', 'block');
  }
})
