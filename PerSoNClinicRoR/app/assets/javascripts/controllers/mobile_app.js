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
      data: { selected_date: selected_date }
    })
  }
});

