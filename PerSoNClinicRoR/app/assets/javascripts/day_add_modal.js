$(document).on('click', '.btn_add', function(e) {
    var date_heading = $('.date-heading').text();   
    $('#currentDate').text(date_heading);
    $('#addMeetingModal').modal('show');
});

$(document).on('click', '.fa-pencil-alt', function(e) {
    $('#addMeetingModal').modal('show');
});
