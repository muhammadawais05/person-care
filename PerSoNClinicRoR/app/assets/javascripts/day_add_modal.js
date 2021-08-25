var add_modal_tick_select = false;
$(document).on('click', '#add-btn-on-calendar', function() {
    var date_heading = $('.date-heading').text();
    $('#currentDate').text(date_heading);
    $('#meetingDate').val(date_heading);
    $('#addMeetingModal').modal('show');
});
$(document).on('show.bs.modal','#addMeetingModal', function (e) {
    $('.start-time').val('');
    $('.end-time').val('');
    $('.fa-check').addClass('hide');
    $('.add-modal-form-error').css('display', 'none');
    add_modal_tick_select = false;
  })

$(document).on('click',".select_patient",function(){
    add_modal_tick_select = true;
});

$(document).on('click', '#add-meeting-modal-btn-apply', function(e) {
    var add_modal_start_time = $('#add-modal-start-time').val();
    var add_modal_end_time = $('#add-modal-end-time').val();
    var date = $('#currentDate').text();
    var start_date = date + ' ' + add_modal_start_time
    var end_date = date + ' '  + add_modal_end_time

    var date_start = new Date(start_date);
    var date_end = new Date(end_date);

    var checkTime = validateTime(date_start, date_end);

    if(add_modal_tick_select != true) {
        e.preventDefault();
        $('.add-modal-form-error').css('display','block');
        $('.add-modal-form-error').text("Please select a patient");
    }
    else if(checkTime) {
        e.preventDefault();
        $('.add-modal-form-error').css('display','block');
        $('.add-modal-form-error').text("The meeting end time should not be the before start time");
    } else {
        $('.add-modal-form-error').css('display','none');
    }
})

function validateTime(start, end) {
    if(start > end) {
        return true;
    }
}

$(document).on('click', '.pagesearch_text', function(e) {
    $('.add-modal-select-tick-error').css('display', 'none');
    $('.add-modal-form-error').css('display', 'none');
})

$(document).on('click', '#add-note-save', function(e) {
    var msg_note = $('#add-note-msg-note').val();
    if(msg_note.trim() == '') {
        e.preventDefault();
        $('.add-note-form-error').text("Note can't be blank!");
        $('.add-note-form-error').css('display','block');
    }
})

$(document).on('click', '.edit_modal_btn_apply', function(e) {
    var edit_reason = $('.edit-modal-reason').val();
    var edit_start_time = $('.edit-modal-start-time').val();
    var edit_end_time = $('.edit-modal-end-time').val();

    var start_t = moment(edit_start_time, 'hh:mm:aa')
    var end_t = moment(edit_end_time, 'hh:mm:aa')

    var checkTime = validateTime(start_t, end_t);

    if(edit_reason.trim() == '') {
        e.preventDefault();
        $('.edit-modal-form-error').text("Reason can't be blank");
        $('.edit-modal-form-error').css('display', 'block');
    } else if(checkTime) {
        e.preventDefault();
        $('.edit-modal-form-error').text("Invalid start/end time");
        $('.edit-modal-form-error').css('display','block');
    }
})
