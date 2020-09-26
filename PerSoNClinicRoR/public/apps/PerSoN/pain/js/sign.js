
var patientSignature = null;
$(document).ready(function (e) {
    patientSignature = new SignatureCapture("patientSignature");    
    // alert(patientSignature);     
    $('#btnsubmit').click(function () {
        var ScheduleItemid = window.localStorage.getItem('scheduleitem'); //alert(ScheduleItemid);
        var locat = $('#geolocation').text();// alert(locat);
        var newDate = new Date();
        var datetime = newDate.today() + " " + newDate.timeNow(); //alert(datetime);
        wsUrl = window.localStorage.getItem("wsUrl").concat("UpdateSignatureSchedule");
        var postRequest = JSON.stringify({ ScheduleItems_ID: ScheduleItemid, signature: patientSignature.toString(), location: locat, signed_date: datetime, AgentID: JSON.parse(localStorage.getItem("Agency")) });
        $.ajax({
            type: "POST",
            url: wsUrl,
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            crossDomain: true,
            data: postRequest,
            success: UpdateSignatureScheduleResult,
            error: function (XMLHttpRequest, textStatus, errorThrown) {
               // console.log(XMLHttpRequest);
                
                alert('Reject your request...');
            }
        });
        function UpdateSignatureScheduleResult(jsonObj) {

            if (jsonObj.d !== 'Failure') {
                alert("Signature added successfully");
                window.location.href = 'schedule.html';
            }

            else {
                alert('Data Conflict');
            }
        }
    });

});
function clearPatientSignature() {

    patientSignature.clear();
}
Date.prototype.today = function () {
    
    return this.getFullYear() + "-" + (((this.getMonth() + 1) < 10) ? "0" : "") + (this.getMonth() + 1) + "-" + ((this.getDate() < 10) ? "0" : "") + this.getDate();
}

// For the time now
Date.prototype.timeNow = function () {
    return ((this.getHours() < 10) ? "0" : "") + this.getHours() + ":" + ((this.getMinutes() < 10) ? "0" : "") + this.getMinutes() + ":" + ((this.getSeconds() < 10) ? "0" : "") + this.getSeconds();
}
