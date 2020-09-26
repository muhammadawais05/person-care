function schedule() {
    var s = window.localStorage.getItem("saveclickcount");
    if (s == 0) {
        window.location.href = 'schedule.html';
    }
    else {
        if (confirm('Please get Patient signature before exit.')) {
            window.location.href = 'signature.html';
        }
        else {
            window.location.href = 'schedule.html';
        }
    }
}
function patient() {
    var s = window.localStorage.getItem("saveclickcount");
    if (s == 0) {
        window.location.href = 'patientlist.html';
    }
    else {
        if (confirm('Please get Patient signature before exit.')) {
            window.location.href = 'signature.html';
        }
        else {
            window.location.href = 'patientlist.html';
        }
    }
}
function logout() {
    var s = window.localStorage.getItem("saveclickcount");
    if (s == 0) {
        window.location.href = 'index.html';
    }
    else {
        if (confirm('Please get Patient signature before exit.')) {
            window.location.href = 'signature.html';
        }
        else {
            window.location.href = 'index.html';
        }
    }
}