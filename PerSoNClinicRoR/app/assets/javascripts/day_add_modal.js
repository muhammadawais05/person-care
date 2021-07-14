$(document).on('click', '#add-btn-on-calendar', function() {
    var date_heading = $('.date-heading').text();
    $('#currentDate').text(date_heading);
    $('#meetingDate').val(date_heading);
    $('#addMeetingModal').modal('show');
});

$(document).on('click', '.edit_modal_btn_apply', function() {
    $('.edit_modal_btn_apply').css("border", "none");
    $('.edit_modal_btn_apply').css("outline", "none");
    $('.edit_modal_btn_apply').css("color", "white");
})
