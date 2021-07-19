$(document).on 'change', '.change-status', ->
    user_id = $(this).data "itemid"
    if $(this).is(':checked')
        status = "active"
    else
        status = "deactive"
    $.post("/users/"+user_id+"/set_status.js", {_method: 'PUT', status: status});



$(document).on 'click', '.report_btn', ->
    div_id = $(this).data "divid"
    if div_id is "depression_weekly_chart"
        $("#depressionweekly_chart").removeClass "hide"
        $("#depressionmonthly_chart").addClass "hide"
    else
        $("#depressionweekly_chart").addClass "hide"
        $("#depressionmonthly_chart").removeClass "hide"


$(document).on 'click', '.wreport_btn', ->
    div_id = $(this).data "divid"
    if div_id is "weightlogs_weekly_chart"
         $("#weightlogsweekly_chart").removeClass "hide"
         $("#weightlogsmonthly_chart").addClass "hide"
    else
        $("#weightlogsweekly_chart").addClass "hide"
        $("#weightlogsmonthly_chart").removeClass "hide"

