 $('#save').click(function () {               
                $("#button_id").removeClass("ui-state-disabled").attr("disabled", true); 
                var stime = $('#stnotifTime').val(); //alert(stime);
                var etime = $('#endnotifTime').val();// alert(etime);               
                var a = window.localStorage.getItem("starttime");
                var b = window.localStorage.getItem("endtime");
                var sdt = new Date(a);
                var day = sdt.getDate();
                var month = sdt.getMonth() + 1;
                var st = (('' + month).length < 2 ? '0' : '') + month + '/' + (('' + day).length < 2 ? '0' : '') + day + '/' + sdt.getFullYear() + ' ' + stime;
                //alert(st);

                var edt = new Date(b);
                var day = edt.getDate();
                var month = edt.getMonth() + 1;
                var et = (('' + month).length < 2 ? '0' : '') + month + '/' + (('' + day).length < 2 ? '0' : '') + day + '/' + edt.getFullYear() + ' ' + etime;
                //alert(et);

                timeinterval(st, et);
                wsUrl = window.localStorage.getItem("wsUrl").concat("UpdateVisit");
                var postRequest = JSON.stringify({ ScheduleItems_ID: QueryString["ScheduleItemid"], starttime: stime, endtime: etime, pnote: $("input[name*=radiob]:checked").val(), units: globalunit, AgentID: JSON.parse(localStorage.getItem("Agency")) });
                //Console.log(postRequest);
                $.ajax({
                    type: "POST",
                    url: wsUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    crossDomain: true,
                    data: postRequest,
                    success: UpdateVisitResult,
                    error: function (XMLHttpRequest, textStatus, errorThrown) {
                        //alert('Reject your request...');
                    }
                });

                function UpdateVisitResult(jsonObj) {
                    alert("saved successfully");                   
                    if (jsonObj.d == 'Failure') {
                        alert('Data Conflict');
                    }
                }              
                window.localStorage.setItem('saveclickcount', 1);
            });

            function timeinterval(start_time, end_time) {
                start_actual_time = new Date(start_time);
                end_actual_time = new Date(end_time);

                var diff = end_actual_time - start_actual_time;

                var diffSeconds = diff / 1000;
                var HH = Math.floor(diffSeconds / 3600);
                var MM = Math.floor(diffSeconds % 3600) / 60;
                var SS = 11;

                var formatted = ((HH < 10) ? ("0" + HH) : HH) + ":" + ((MM < 10) ? ("0" + MM) : MM);
                //alert(formatted);
                var n = formatted;
                var t = new Array();
                t = n.split(":");
                var hur = t[0];
                var min = t[1];
                var minit = (hur * 60); //alert(minit);
                var format = parseInt(minit) + parseInt(min); //alert(format);
                uni = ((format / 60) * 100 / 25);// alert(uni);
                setunit(uni);
                return uni;
                return formatted;
            }
            function setunit(uni) {
                globalunit = uni;
                // alert(globalunit);
                return globalunit;
            }
           