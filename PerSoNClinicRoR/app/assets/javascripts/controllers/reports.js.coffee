$(document).on 'click', '.report_btn', ->
	div_id = $(this).data "divid"
	if div_id is "weekly_chart"
		$("#weekly_chart").removeClass "hide"
		$("#monthly_chart").addClass "hide"
	else
		$("#weekly_chart").addClass "hide"
		$("#monthly_chart").removeClass "hide"



$(document).on 'click', '.wreport_btn', ->
	div_id = $(this).data "divid"
	if div_id is "weightlogs_weekly_chart"	
	     $("#weightlogsweekly_chart").removeClass "hide"
	     $("#weightlogsmonthly_chart").addClass "hide"
	else 	
	    $("#weightlogsweekly_chart").addClass "hide"
	    $("#weightlogsmonthly_chart").removeClass "hide"