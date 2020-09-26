

$(document).ready(function (e) {

   
        if (navigator.geolocation) {
            var options = { timeout: 60000, enableHighAccuracy: true };
            navigator.geolocation.getCurrentPosition(showPosition);

        } else {
            alert("Sorry, browser does not support geolocation!");
        }
    

    function showPosition(position) {
        //console.log(position);
        var reverseGeocoder = new google.maps.Geocoder();
        var currentPosition = new google.maps.LatLng(position.coords.latitude, position.coords.longitude);
        reverseGeocoder.geocode({ 'latLng': currentPosition }, function (results, status) {
            if (status == google.maps.GeocoderStatus.OK) {
                if (results[0]) {
                    loc = results[0].formatted_address;
                    document.getElementById("geolocation").innerHTML = loc;
                }
                else {
                    navigator.notification.alert('Unable to detect your address.');
                }
            } else {
                navigator.notification.alert('Unable to detect your address.');
            }
        });
    } 
});


    