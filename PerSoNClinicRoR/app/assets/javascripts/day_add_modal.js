$(document).on('click', '.btn_add', function() {
    var date_heading = $('.date-heading').text();   
    $('#currentDate').text(date_heading);
    $('#addMeetingModal').modal('show');
});

$(document).on('click', '.fa-pencil-alt', function() {
    //$('#addMeetingModal').modal('show');
    alert("Hello");
    if ($.get('/edit_meeting')) {
        $('#addMeetingModal').modal('show');
    }
    
});
