 function onBodyLoad() {
            document.addEventListener("deviceready", onDeviceReady, false);
        }
 function onDeviceReady() {    
     document.addEventListener("backbutton", back, false);
    
     window.localStorage.setItem('saveclickcount', 0);
        }
        function back() {

            history.go(-1);
        }