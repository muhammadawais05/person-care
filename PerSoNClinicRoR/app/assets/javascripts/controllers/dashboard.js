var onTimechange;

$(document).on('click', '.day', function(e) {
  var date, day, elm;
  elm = $(e.target);
  day = elm.text();
  date = elm.closest('#calendarWrap').find('.date-heading').text();
  $('#currentDate').text(day + ' ' + date);
  $('#meetingDate').val(day + ' ' + date);

  var current_date = moment(moment().format("DD/MM/YYYY"),'DD/MM/YYYY');

  var selected_date = moment(moment($('#currentDate').text()).format("DD/MM/YYYY"),'DD/MM/YYYY');

  var elmClass = this.className.split(" ");

  var months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  if(elmClass.includes("prev-month")) {
    selected_date = moment(moment($('#currentDate').text()).subtract(1, 'month').format("DD/MM/YYYY"),'DD/MM/YYYY');

    var updated_day = selected_date.format('D');
    var updated_month = selected_date.format('M') - 1;
    var updated_year = selected_date.format('Y');

    var updated_current_date = updated_day + ' ' + months[updated_month] + ', ' + updated_year;

    $('#currentDate').text(updated_current_date);
    $('#meetingDate').val(updated_current_date);

  } else if(elmClass.includes("next-month")) {
    selected_date = moment(moment($('#currentDate').text()).add(1, 'M').format("DD/MM/YYYY"),'DD/MM/YYYY');

    var updated_day = selected_date.format('D');
    var updated_month = selected_date.format('M') - 1;
    var updated_year = selected_date.format('Y');

    var updated_current_date = updated_day + ' ' + months[updated_month] + ', ' + updated_year;

    $('#currentDate').text(updated_current_date);
    $('#meetingDate').val(updated_current_date);

  }

  if(current_date.isAfter(selected_date)) {
    $.ajax({
      type: 'GET',
      beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
      url: "/dashboard/calendar?calender_type=day&current_date=" + $('#currentDate').text() + "&start_date=" + $('#currentDate').text()
    });
  } else {
    $('#addMeetingModal').modal('show');
  }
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

  if ( $('.time').length > 0 ){
    $('.time').datetimepicker({
      format: 'LT   Z'
    });
  }

  if ( $('.datepicker').length > 0 ){
    $('.datepicker').datetimepicker({
      viewMode: 'years',
      format: 'DD MMM, YYYY'
    });
  }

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

$(function () {
  $('[data-toggle="tooltip"]').tooltip({
    placement: function (context, source) {
      if ($(source).offset().top - $(window).scrollTop() < 230) {
        return "bottom";
      }
      return "top";
    }
  })
})
