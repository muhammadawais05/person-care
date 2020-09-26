$(document).on 'click', '.report_btn', ->
	div_id = $(this).data "divid"
	if div_id is "pain_weekly_chart"
		$("#pain_weekly_chart").removeClass "hide"
		$("#pain_monthly_chart").addClass "hide"
	else
		$("#pain_weekly_chart").addClass "hide"
		$("#pain_monthly_chart").removeClass "hide"
