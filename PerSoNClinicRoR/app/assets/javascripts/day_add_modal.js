$(document).on('click', '.btn_add', function() {
    var date_heading = $('.date-heading').text();   
    $('#currentDate').text(date_heading);
    $('#addMeetingModal').modal('show');
});
