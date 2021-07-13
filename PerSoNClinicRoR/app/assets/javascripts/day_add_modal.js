$(document).on('click', '#add-btn-on-calendar', function() {
    var date_heading = $('.date-heading').text();
    $('#currentDate').text(date_heading);
    $('#addMeetingModal').modal('show');
});
