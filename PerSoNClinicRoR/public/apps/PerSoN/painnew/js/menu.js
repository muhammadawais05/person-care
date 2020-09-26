// JavaScript source code
$(document).ready(function () {
    var userdata = JSON.parse(localStorage.getItem("LoginInfo"));
    $('#lblAgentName2').text(window.localStorage.getItem("AgencyName"));
     //alert(QueryString["patientId"]);
    //alert(QueryString["ScheduleItemid"]);
    var headerStr = "";
    wsUrl = window.localStorage.getItem("wsUrl").concat("GetProgressTitle");
    var postRequest = JSON.stringify({ PatientID: QueryString["patientId"], ScheduleItemID: QueryString["ScheduleItemid"], AgentID: JSON.parse(localStorage.getItem("Agency")) });
    $.ajax({
        type: "POST",
        url: wsUrl,
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        crossDomain: true,
        data: postRequest,
        success: GetProgressTitleResult,
        error: function (XMLHttpRequest, textStatus, errorThrown) {
             //alert('Reject your request...');
        }
    });
    function GetProgressTitleResult(jsonObj) {
       // alert('success');
      //  console.log(jsonObj.d);
        if (jsonObj.d !== 'Failure') {
            var jsonData = JSON.parse(jsonObj.d);
            $.each(jsonData.ProgressTital, function (index, progress) {
                var title = progress.head;
                var string = title.replace(/\//g, '');
                var str = string.replace(/ +/g, "");
                var uri = str + '.html';
                headerStr += '<li>';
                headerStr += '<a rel="external" data-ajax="false" font style="white-space:remove;" href="' + uri + '?ScheduleItemid=' + QueryString["ScheduleItemid"] + '&patientId=' + QueryString["patientId"] + '&Title=' + progress.head + '&Assessmentid=' + QueryString["Assessmentid"] + '&AssignmentTrackerid=' + QueryString["AssignmentTrackerid"] + '" >';
                headerStr += '<p>' + progress.head + '</p>';
                headerStr += '</li>';

            });
            $("#submenu").html(headerStr);
            $("#submenu").listview('refresh');      
        }
        else {
            alert('Data Conflict');
        }        
    }
});
