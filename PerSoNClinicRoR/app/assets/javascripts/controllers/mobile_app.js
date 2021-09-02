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

var start_t;
var current_time
var dispaly_slots = true;
$(document).on('click','.shift',function(e) {
  var selected_day = $('.day').hasClass('has-events');
  var selected_day_val;
  if(selected_day) {
    selected_day_val = $('.has-events > div').text() + ' ' + $('.date-heading').text();
    var selected_date = moment(selected_day_val);
    var today_date = moment().toDate();
    if(selected_date.isAfter(today_date)) {
      dispaly_slots = false;
    }
  }
  if($('.shift').hasClass('selected')) {
    var selected_start_t = $('.selected').attr('data-start');
    start_t = moment(selected_start_t, 'hh:mm:aa');
    current_time = moment();
  }
})

$(document).on('click', '.meeting-submit-button', function(e) {
  if(!$('.shift').hasClass('selected')) {
    e.preventDefault();
    $('.my-meetings-form-error').text("Please select a slot");
    $('.my-meetings-form-error').css('display', 'block');
  } else {
    if(current_time.isAfter(start_t)) {
      if(dispaly_slots) {
        e.preventDefault();
        $('.my-meetings-form-error').text("The selected time slot has passed");
        $('.my-meetings-form-error').css('display', 'block');
      }
    }
  }
})

$(document).on('click', '.day', function(e) {
  if ($('#spinnerContainer').attr('data-mobile-view')) {
    $('.day').removeClass('has-events');

    var elm = $(e.target);
    var elm_tagname = $(e.target).prop('tagName');

    if(elm_tagname == 'DIV') {
      elm.parent().addClass('has-events');
    }

    var selected_month = $('.date-heading').text();
    var selected_date = moment().set('month', selected_month);
    selected_date = selected_date.date(elm.text());
    selected_date = selected_date.toISOString();
    var url = `/mobile_apps/my_meetings?current_date=${selected_date}&calender_type=month&access_token=${window.accessToken}`
    window.location.href = url;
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
