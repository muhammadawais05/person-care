// JavaScript source code
var li_click;
var text = "";
var i = 0;
var clicklicount = 0;
var setname = "";
var setcount = 0;
var headerbg;
var clas;
var heada;


  var access_token = "";

 


    function access_token_set(token_get)
    {
       access_token=token_get; 
    }

$('.toggle').click(function (e) {

    e.preventDefault();

    var $this = $(this);
    window.localStorage.setItem('clickhead', $(this).text());

    $('i').removeClass('.fa fa-minus');
    $('i').addClass('.fa fa-plus');

    if ($this.next().hasClass('show')) {
      $(this).parent().parent().find('a').css('background', 'linear-gradient(to bottom, #fdaa4c 0%, #f47322 100%)');
        $this.next().removeClass('show');
        $this.next().slideUp(350);
        //    $this.parent().find('.fa-chevron-down').css('transform', 'rotate(0deg)');
        // $this.parent().find('.fa-minus').addClass('.fa fa-plus');
        $this.parent().find('i').removeClass('.fa fa-minus');
        $this.parent().find('i').addClass('.fa fa-plus');

    } else {
      $(this).parent().parent().find('a').css('background', 'linear-gradient(to bottom, #fdaa4c 0%, #f47322 100%)');
      $(this).css('background', '#4E5266');
        $this.parent().parent().find('li .inner').removeClass('show');
        $this.parent().parent().find('li .inner').slideUp(350);
        $this.next().toggleClass('show');
        $this.next().slideToggle(350);
        //    $this.parent().find('.fa-chevron-down').css('transform', 'rotate(180deg)');
        // $this.parent().find('.fa-plus').addClass('.fa fa-minus');
        $this.parent().find('i').removeClass('.fa fa-plus');
        $this.parent().find('i').addClass('.fa fa-minus');

    }
});
//var swiper = new Swiper('.swiper-container');
var swiper = new Swiper('.swiper-container', {
    pagination: '.swiper-pagination',
    paginationClickable: true,
    nextButton: '.swiper-button-next',
    prevButton: '.swiper-button-prev',
    spaceBetween: 30
});

function setansclick(getvalue, question_id, term1, question_type) {
       // alert("hi :" + question_id + " : " + term1 + ":" + question_type);
    if (term1 == 1) {
        var symptom_term = "S";
    } else if (term1 == 2) {
        var symptom_term = "F";
    } else if (term1 == 3) {
        var symptom_term = "I";
    } else if (term1 == 4) {
        var symptom_term = "P";
    }
     //   alert(symptom_term);
    var current_select_sympt = window.localStorage.getItem('current_select_sympt');
    if (current_select_sympt == "Others") {
        var quest_syptoms_id = question_id + "~" + getvalue.value + "~" + "S" + "~" + "95" + ";";
        var key = current_select_sympt + "_" + question_id;
        var ans = question_id + getvalue.value;
        window.localStorage.setItem(question_id, ans);
        window.localStorage.setItem(key, quest_syptoms_id);
        if (getvalue.value == "Yes") {
            window.localStorage.setItem('others_answer', 'Yes');
            Others(question_id);
        } else if (getvalue.value == "No") {
            window.localStorage.setItem('others_answer', 'No');
            pophide();
        }
    } else {

       // var quest = $(getvalue).parent().parent().find('a').attr('class');
       // symptom_term = $(getvalue).parent().parent().find('a').attr('id');
        var quest_syptoms_id = question_id + "~" + getvalue.value + "~" + symptom_term + "~" + question_type + ";";
        var key = current_select_sympt + "_" + question_id;
        var ans = question_id + getvalue.value;
        window.localStorage.setItem(question_id, ans);
        window.localStorage.setItem(key, quest_syptoms_id);
    }
}


//var locationUrl = "http://124.124.120.106:3000";
  var locationUrl = "https://person-clinic.com";
  var $li = $('.inner li').click(function () {
    headerbg = '#4E5266';
      $(".loader").show();
     // alert(this.textContent);
    var bg_color = this.style.background;
    var bg_color = document.getElementById(this.textContent).style.backgroundColor
    var test = document.getElementsByClassName("answer_click");
   
    var clickhead = window.localStorage.getItem('clickhead');
    window.localStorage.setItem('this', this);
//    $(this).parent().parent().find('a').css('background', headerbg);
    $(this).parent().parent().find('a').css('color', '#ff0000');

    clas = document.getElementById(this.textContent).parentElement;
    heada = clas.parentElement;

    if (bg_color == "") {
        $(this).css('background', '#b1b1cd');

        if (text == "") {
            count = window.localStorage.getItem(clickhead);

            if (count == NaN || count == null) {
                i = 0;
                i++;
            } else {
                i = parseInt(count);
                i++;

            }
            // alert(i);
            var prv_text = window.localStorage.getItem('select_sympt');
            if (prv_text != "") {
                // alert(prv_text);
                var prv_text = window.localStorage.getItem('select_sympt');
                text = prv_text + "~" + this.textContent;
                window.localStorage.setItem('select_sympt', text);
                window.localStorage.setItem(clickhead, i);
            } else {
                text = "~" + this.textContent;
                window.localStorage.setItem('select_sympt', text);
                window.localStorage.setItem(clickhead, i);
            }

        } else {
            count = window.localStorage.getItem(clickhead);
            if (count == NaN || count == null) {
                i = 0;
                i++;
            } else {
                i = parseInt(count);
                i++;
            }
            // alert(i)
            var prv_text = window.localStorage.getItem('select_sympt');
            text = prv_text + "~" + this.textContent;
            window.localStorage.setItem('select_sympt', text);
            window.localStorage.setItem(clickhead, i);

        }


    }

    headerbg = '#4E5266';
//                               $(this).parent().parent().find('a').css('background-color');
    var classname = $(this).attr('class');
    window.localStorage.setItem('current_select_sympt', this.textContent);
    openpop(headerbg, classname);
    // modal.style.display = "block";

    //alert("hi1");
    //getquestion_answer();

});

  var $a = $('#Others').click(function () {
      $(".loader").show();
    // alert(this.text);
    var ot_text = "Others";
    var text_color = this.style.color;
    var test = document.getElementsByClassName("answer_click");
    var clickhead = window.localStorage.getItem('clickhead');
    window.localStorage.setItem('this', this);
    // alert(text_color);
    if (text_color == "") {
        $(this).css('color', '#ff0000');
        if (text == "") {
            count = window.localStorage.getItem(clickhead);

            if (count == NaN || count == null) {
                i = 0;
                i++;
            } else {
                i = parseInt(count);
                i++;

            }
            // alert(i);
            var prv_text = window.localStorage.getItem('select_sympt');
            if (prv_text != "") {
                // alert(prv_text);
                var prv_text = window.localStorage.getItem('select_sympt');
                text = prv_text + "~" + ot_text;
                window.localStorage.setItem('select_sympt', text);
                window.localStorage.setItem(clickhead, i);
            } else {
                text = "~" + ot_text;
                window.localStorage.setItem('select_sympt', text);
                window.localStorage.setItem(clickhead, i);
            }

        } else {
            count = window.localStorage.getItem(clickhead);
            if (count == NaN || count == null) {
                i = 0;
                i++;
            } else {
                i = parseInt(count);
                i++;
            }
            // alert(i)
            var prv_text = window.localStorage.getItem('select_sympt');
            text = prv_text + "~" + ot_text;
            window.localStorage.setItem('select_sympt', text);
            window.localStorage.setItem(clickhead, i);

        }
    }
    headerbg = $(this).css('background-color');
    window.localStorage.setItem('current_select_sympt', "Others");
    openpop(headerbg, "95");
});

function openpop(headerbg, classsname) {
    $('.modalbody').css('background-color', headerbg);
    getquestion(classsname);
}



$('.modalbody').onclick = function () {
    modal.style.display = "none";
}




$('#popcancel').onclick = function () {

}

// When the user clicks on <span> (x), close the modal
$('.closed').onclick = function () {
    modal.style.display = "none";
}

function doModal(placementId, heading, formContent, question_id, question_type, question_name, sympt, i) {
    $(".loader").hide();
    var contentstr = '';
    contentstr = '<form class="model" style="margin:5px;">';
    contentstr += '<div class="modalbody"  style="background-color:' + headerbg + ';border-radius: 0.3em" id="modalbody_' + '15' + '">';
    contentstr += '<a style="color:white; font-size:90%;font-style:oblique" class="' + question_type + '" id="' + sympt + '">' + question_name + '</a>';
    contentstr += '</div>';
   // alert(question_type);
    if (sympt == "S") {
        contentstr += '<fieldset id="group1">';
        contentstr += ' <div class="row" style="margin:0">';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" id="' + question_id + 'None" onClick="setansclick(this,' + question_id + "," + 1 +","+ question_type + ');" type="radio" value="None" name="group1"  >None  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" id="' + question_id + 'Mild" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" value="Mild" name="group1" >Mild  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" id="' + question_id + 'Moderate" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" value="Moderate" name="group1" >Moderate  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" id="' + question_id + 'Severe" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" value="Severe" name="group1">Severe  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" id="' + question_id + 'Very severe" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" value="Very severe" name="group1">Very severe  ';
        contentstr += '</div>';
        if (question_type == "27" || question_type == "28" || question_type == "29" || question_type == "30" || question_type == "31" || question_type == "32") {
           // alert(question_type);
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" id="' + question_id + 'Not sexually active" value="Not sexually active" name="group1">Not sexually active  ';
            contentstr += '</div>';
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" id="' + question_id + 'Prefer not to answer" value="Prefer not to answer" name="group1">Prefer not to answer  ';
            contentstr += '</div>';
        }
        if (question_type == "60") {
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 1 + "," + question_type + ');" type="radio" id="' + question_id + 'Not applicable" value="Not applicable" name="group1">Not applicable  ';
            contentstr += '</div>';
        }
        contentstr += '</div>';
        contentstr += ' </fieldset>';
       
    }
    else if (sympt == "F") {
        contentstr += '<fieldset id="group1">';
        contentstr += ' <div class="row" style="margin:0">';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Never" value="Never" name="group1">Never  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += ' <input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Rarely" value="Rarely" name="group1">Rarely  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Occasionally" value="Occasionally" name="group1">Occasionally  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Frequently" value="Frequently" name="group1">Frequently';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Almost constantly" value="Almost constantly" name="group1">Almost constantly  ';
        contentstr += '</div>';
        if (question_type == "27" || question_type == "28" || question_type == "29" || question_type == "30" || question_type == "31" || question_type == "32") {
           // alert(question_type);
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Not sexually active" value="Not sexually active" name="group1">Not sexually active  ';
            contentstr += '</div>';
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 2 + "," + question_type + ');" type="radio" id="' + question_id + 'Prefer not to answer" value="Prefer not to answer" name="group1">Prefer not to answer  ';
            contentstr += '</div>';
        }
        contentstr += '</div>';
        contentstr += ' </fieldset>';
    }
    else if (sympt == "I") {
        contentstr += '<fieldset id="group1">';
        contentstr += ' <div class="row" style="margin:0">';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 3 + "," + question_type + ');" type="radio" id="' + question_id + 'Not at all" value="Not at all" name="group1">Not at all  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += ' <input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 3 + "," + question_type + ');" type="radio" id="' + question_id + 'A little bit" value="A little bit" name="group1">A little bit  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 3 + "," + question_type + ');" type="radio" id="' + question_id + 'Somewhat" value="Somewhat" name="group1">Some what  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 3 + "," + question_type + ');" type="radio" id="' + question_id + 'Quite a bit" value="Quite a bit" name="group1">Quite a bit  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 3 + "," + question_type + ');" type="radio" id="' + question_id + 'Very much" value="Very much" name="group1">Very much  ';
        contentstr += '</div>';
        contentstr += '</div>';
        contentstr += ' </fieldset>';
    }
    else if (sympt == "P") {
        contentstr += '<fieldset id="group1">';
        contentstr += ' <div class="row" style="margin:0">';
        contentstr += ' <div class="col-xs-4">';
        contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 4 + "," + question_type + ');" type="radio" id="' + question_id + 'Yes" value="Yes" name="group1">Yes  ';
        contentstr += '</div>';
        contentstr += ' <div class="col-xs-4">';
        contentstr += ' <input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 4 + "," + question_type + ');" type="radio" id="' + question_id + 'No" value="No" name="group1">No  ';
        contentstr += '</div>';
        if (question_type == "27" || question_type == "28" || question_type == "29" || question_type == "30" || question_type == "31" || question_type == "32") {
          //  alert(question_type);
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 4 + "," + question_type + ');" type="radio" id="' + question_id + 'Not sexually active" value="Not sexually active" name="group1">Not sexually active  ';
            contentstr += '</div>';
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 4 + "," + question_type + ');" type="radio" id="' + question_id + 'Prefer not to answer" value="Prefer not to answer" name="group1">Prefer not to answer  ';
            contentstr += '</div>';
        }
        if (question_type == "77" || question_type == "78" || question_type == "93") {
            contentstr += ' <div class="col-xs-4">';
            contentstr += '<input class="' + i + '" onClick="setansclick(this,' + question_id + "," + 4 + "," + question_type + ');" type="radio" id="' + question_id + 'Not applicable" value="Not applicable" name="group1">Not applicable  ';
            contentstr += '</div>';
        }
        contentstr += '</div>';
        contentstr += ' </fieldset>';
    }
    
    contentstr += '  </form>';
    var current_select_sympt = window.localStorage.getItem('current_select_sympt');
    if (current_select_sympt == "Others") {
        contentstr += '<form class="model"><div id="other_insert" style="Display:none;margin:5px;">';
       // contentstr += '<a>Please list any other symptoms</a>';
        contentstr += '</div></form>';
    }
    $('#popup').append(contentstr);
    modal.style.display = "block";
    var ans_select = window.localStorage.getItem(question_id);
   // alert(question_id+ans_select);
    if (ans_select != "" && ans_select != "null" && ans_select != null) {
        var ans_id = document.getElementById(ans_select);
        ans_id.checked = true;
        if (current_select_sympt == "Others" && ans_select == "125Yes") {
            Others(question_id);
        } else if (current_select_sympt == "Others" && ans_select == "125No") {
            pophide();
        }
    }
}





function hideModal() {
    // Using a very general selector - this is because $('#modalDiv').hide
    // will remove the modal window but not the mask
    $('.modal.in').modal('hide');
}



var modal = document.getElementById('myModal');

// Get the button that opens the modal
var btn = document.getElementById("myBtn");





// When the user clicks the button, open the modal 
btn.onclick = function () {
    modal.style.display = "block";
}

function Others(question_id) {
    document.getElementById("other_insert").innerHTML = "";
    //alert("hai");
    var contenstr = '';
    contentstr = 'Please list any other symptoms<table style="width:100%">';
    contenstr += '<th>';
    contentstr += '  <tr>';
    contentstr += ' <th>';
    contentstr += ' <textarea class="form-control" id="126" rows="5" cols="20" name="comment">';
    contentstr += '</textarea>';
    contentstr += '</th>';
    contentstr += ' <th>';
    contentstr += 'What was the SEVERITY of this symptom at its WORST?<br />';
    contentstr += '<form>';
    contentstr += '  <fieldset id="group1">';
    contentstr += ' <div class="row" style="margin:0">';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="1" id="126None" onClick="otheransclick(this,126);" type="radio" value="None" name="group1">None';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="1" id="126Mild" onClick="otheransclick(this,126);" type="radio" value="Mild" name="group1">Mild';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="1" id="126Moderate" onClick="otheransclick(this,126);" type="radio" value="Moderate" name="group1">Moderate';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="1" id="126Severe" onClick="otheransclick(this,126);" type="radio" value="Severe" name="group1">Severe';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="1" id="126Very Severe" onClick="otheransclick(this,126);" type="radio" value="Very Severe" name="group1">Very Severe';
    contentstr += '</div>';
    contentstr += '</div>';
    contentstr += ' </fieldset>';
    contentstr += ' </form>';
    contentstr += '</th>';
    contentstr += '</tr>';
    contentstr += '<tr>';
    contentstr += '<th>';
    contentstr += '<textarea class="form-control" id="127" rows="5" cols="20" name="comment" ></textarea>';
    contentstr += '</th>';
    contentstr += '<th>';
    contentstr += 'What was the SEVERITY of this symptom at its WORST?<br />';
    contentstr += '<form>';
    contentstr += '<fieldset id="group1">';
    contentstr += ' <div class="row" style="margin:0">';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="2" id="127None" onClick="otheransclick(this,127);" type="radio" value="None" name="group1">None';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="2" id="127Mild" onClick="otheransclick(this,127);" type="radio" value="Mild" name="group1">Mild';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="2" id="127Moderate" onClick="otheransclick(this,127);" type="radio" value="Moderate" name="group1">Moderate';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="2" id="127Severe" onClick="otheransclick(this,127);" type="radio" value="Severe" name="group1">Severe';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="2" id="127Very Severe" onClick="otheransclick(this,127);" type="radio" value="Very Severe" name="group1">Very Severe';
    contentstr += '</div>';
    contentstr += '</div>';
    contentstr += '</fieldset>';
    contentstr += '</form>';
    contentstr += '</th>';
    contentstr += '</tr>';
    contentstr += '<tr>';
    contentstr += '<th>';
    contentstr += '<textarea class="form-control" id="128" rows="5" cols="20" name="comment" ></textarea>';
    contentstr += '</th>';
    contentstr += ' <th>';
    contentstr += ' What was the SEVERITY of this symptom at its WORST?<br />';
    contentstr += ' <form>';
    contentstr += ' <fieldset id="group1">';
    contentstr += ' <div class="row" style="margin:0">';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="3" id="128None" onClick="otheransclick(this,128);" type="radio" value="None" name="group1">None';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="3" id="128Mild" onClick="otheransclick(this,128);" type="radio" value="Mild" name="group1">Mild';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="3" id="128Moderate" onClick="otheransclick(this,128);" type="radio" value="Moderate" name="group1">Moderate';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="3" id="128Severe" onClick="otheransclick(this,128);" type="radio" value="Severe" name="group1">Severe';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="3" id="128Very Severe" onClick="otheransclick(this,128);" type="radio" value="Very Severe" name="group1">Very Severe';
    contentstr += '</div>';
    contentstr += '</div>';
    contentstr += ' </fieldset>';
    contentstr += '</form>';
    contentstr += '</th>';
    contentstr += '</tr>';
    contentstr += ' <tr>';
    contentstr += ' <th>';
    contentstr += '   <textarea class="form-control" id="129" rows="5" cols="20" name="comment" ></textarea>';
    contentstr += '  </th>';
    contentstr += ' <th>';
    contentstr += '  What was the SEVERITY of this symptom at its WORST?<br />';
    contentstr += '<form>';
    contentstr += ' <fieldset id="group1">';
    contentstr += ' <div class="row" style="margin:0">';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="4" id="129None" onClick="otheransclick(this,129);" type="radio" value="None" name="group1">None';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="4" id="129Mild" onClick="otheransclick(this,129);" type="radio" value="Mild" name="group1">Mild';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="4" id="129Moderate" onClick="otheransclick(this,129);" type="radio" value="Moderate" name="group1">Moderate';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="4" id="129Severe" onClick="otheransclick(this,129);" type="radio" value="Severe" name="group1">Severe';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="4" id="129Very Severe" onClick="otheransclick(this,129);" type="radio" value="Very Severe" name="group1">Very Severe';
    contentstr += '</div>';
    contentstr += '</div>';
    contentstr += '</fieldset>';
    contentstr += '</form>';
    contentstr += '</th>';
    contentstr += '</tr>';
    contentstr += '<tr>';
    contentstr += '<th>';
    contentstr += '  <textarea  name="comment" id="130" class="form-control" rows="5" cols="20" ></textarea>';
    contentstr += '</th>';
    contentstr += ' <th>';
    contentstr += '  What was the SEVERITY of this symptom at its WORST?<br />';
    contentstr += '<form>';
    contentstr += ' <fieldset id="group1">';
    contentstr += ' <div class="row" style="margin:0">';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="5" id="130None" onClick="otheransclick(this,130);" type="radio" value="None" name="group1">None';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="5" id="130Mild" onClick="otheransclick(this,130);" type="radio" value="Mild" name="group1">Mild';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="5" id="130Moderate" onClick="otheransclick(this,130);" type="radio" value="Moderate" name="group1">Moderate';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += ' <input class="5" id="130Severe" onClick="otheransclick(this,130);" type="radio" value="Severe" name="group1">Severe';
    contentstr += '</div>';
    contentstr += ' <div class="col-xs-4">';
    contentstr += '  <input class="5" id="130Very Severe" onClick="otheransclick(this,130);" type="radio" value="Very Severe" name="group1">Very Severe';
    contentstr += '</div>';
    contentstr += '</div>';
    contentstr += '</fieldset>';
    contentstr += '</form>';
    contentstr += '</th>';
    contentstr += '</tr>';
    contentstr += '</table>';
    // alert("hai1233");

    $('#other_insert').append(contentstr);
    document.getElementById("other_insert").style.display = "block";
    for (var i = 1; i <= 5; i++) {
        var key_qid = question_id + i;
        var key_entersympt = key_qid + "text";
        //   alert(key_qid);
        var ans_select = window.localStorage.getItem(key_qid);
        var entersympt_select = window.localStorage.getItem(key_entersympt);
        //  alert(entersympt_select);
        if (ans_select != "" && ans_select != "null" && ans_select != null) {
            var ans_id = document.getElementById(ans_select);
            ans_id.checked = true;
        }
        if (entersympt_select != "" && entersympt_select != "null" && entersympt_select != null) {
            document.getElementById(key_qid).value = entersympt_select;

        }
    }
}
function otheransclick(getvalue, question_id) {
    // alert(question_id);
    var enter_symptoms = document.getElementById(question_id).value;
    // alert(enter_symptoms);
    if (enter_symptoms != "") {
        var current_select_sympt = window.localStorage.getItem('current_select_sympt');
        //var quest_syptoms_id = question_id + "~" + getvalue.value + "~" + "S" + "~" + "96" + "~" + enter_symptoms + ";";
      //  var key = current_select_sympt + "_" + question_id;
        var ans = question_id + getvalue.value;
        //var en_symp_key = question_id + "text";
        //alert(en_symp_key + " " + enter_symptoms);
      //  window.localStorage.setItem(en_symp_key, enter_symptoms);
        window.localStorage.setItem(question_id, ans);
      //  window.localStorage.setItem(key, quest_syptoms_id);
    } else {
        $(getvalue).attr('checked', false);      
        window.localStorage.setItem(question_id, "");
        waring_popup("Please enter symptom first");
    }
}
function pophide() {
    //$('#other_insert').parentElement.removeChild("table");
    //var child = document.getElementsByTagName("table");
    document.getElementById("other_insert").innerHTML = "";
    document.getElementById("other_insert").style.display = "none";
}

var popcancel = document.getElementById("popcancel");
var popsubmit = document.getElementById("popsubmit");
popsubmit.onclick = function () {
    var symp_name = window.localStorage.getItem('current_select_sympt');
    //alert(symp_name);
    var set_any_one = "";
    if (symp_name != "Others") {

        if (symp_name != null && symp_name != "null" && symp_name != "") {
            var get_symt_ques_count = window.localStorage.getItem(symp_name);
            var id_array = localStorage.getItem(symp_name + get_symt_ques_count);
            arr = id_array.split(',');
            for (var j = 0; j < get_symt_ques_count; j++) {
                var key = symp_name + "_" + arr[j];
                // alert(key);
                var get_symt_ans = window.localStorage.getItem(key);
                //  alert(get_symt_ans);
                if (get_symt_ans != null && get_symt_ans != "null" && get_symt_ans != "") {
                    set_any_one = "set";
                    modal.style.display = "none";
                } else if (j == get_symt_ques_count - 1) {
                    if (set_any_one == "set") {
                        // alert(get_symt_ans + " : " + set_any_one);
                        modal.style.display = "none";
                    } else if ((get_symt_ans == "" || get_symt_ans == "null" || get_symt_ans == null)) {
                        waring_popup("please select answer");
                    }
                }
            }
        }
    } else {
       
        var others_answer = window.localStorage.getItem('others_answer');
        if (others_answer == "null" || others_answer == null) {
            waring_popup("please select answer");
        }
        else if (others_answer == "Yes") {
            window.localStorage.setItem('others_click', 'set');
            var question_id = window.localStorage.getItem('current_ques_id');
            //  alert(parseInt(question_id, 10) + 1 + "text");
            var frenter_sym = document.getElementById(parseInt(question_id, 10) + 1).value;
            var seenter_sym = document.getElementById(parseInt(question_id, 10) + 2).value;
            var thenter_sym = document.getElementById(parseInt(question_id, 10) + 3).value;
            var foenter_sym = document.getElementById(parseInt(question_id, 10) + 4).value;
            var fienter_sym = document.getElementById(parseInt(question_id, 10) + 5).value;

            var frenter_sym_ans = get_symptomsans(parseInt(question_id, 10) + 1);
            var seenter_sym_ans = get_symptomsans(parseInt(question_id, 10) + 2);
            var thenter_sym_ans = get_symptomsans(parseInt(question_id, 10) + 3);
            var foenter_sym_ans = get_symptomsans(parseInt(question_id, 10) + 4);
            var fienter_sym_ans = get_symptomsans(parseInt(question_id, 10) + 5);

            var fquid = parseInt(question_id, 10) + 1;
            var squid = parseInt(question_id, 10) + 2;
            var thquid = parseInt(question_id, 10) + 3;
            var foquid = parseInt(question_id, 10) + 4;
            var fiquid = parseInt(question_id, 10) + 5;

            if (frenter_sym != "" && frenter_sym_ans != "null" && frenter_sym_ans != null) {
                frenter_sym_ans = frenter_sym_ans.slice(3);              
                get_symptomsname(frenter_sym, frenter_sym_ans, fquid, symp_name);
            }
            if (seenter_sym != "" && seenter_sym_ans != "null" && seenter_sym_ans != null) {
                seenter_sym_ans = seenter_sym_ans.slice(3);
                get_symptomsname(seenter_sym, seenter_sym_ans, squid, symp_name);
            }
            if (thenter_sym != "" && thenter_sym_ans != "null" && thenter_sym_ans != null) {
                thenter_sym_ans = thenter_sym_ans.slice(3);
                get_symptomsname(thenter_sym, thenter_sym_ans, thquid, symp_name);
            }
            if (foenter_sym != "" && foenter_sym_ans != "null" && foenter_sym_ans != null) {
                foenter_sym_ans = foenter_sym_ans.slice(3);
                get_symptomsname(foenter_sym, foenter_sym_ans, foquid, symp_name);
            }
            if (fienter_sym != "" && fienter_sym_ans != "null" && fienter_sym_ans != null) {
                fienter_sym_ans = fienter_sym_ans.slice(3);
                get_symptomsname(fienter_sym, fienter_sym_ans, fiquid, symp_name);
            }


            if (frenter_sym != null && frenter_sym != "" && frenter_sym != "null") {
                if (frenter_sym_ans != null && frenter_sym_ans != "" && frenter_sym_ans != "null") {
                    set_any_one = "set";
                } else {
                    set_any_one = "";
                    waring_popup("Please select answer in first symptoms");
                }
            } else {
                waring_popup("Please provide your symptoms and answers");
            }
            if (seenter_sym != null && seenter_sym != "" && seenter_sym != "null" && set_any_one != "") {
                if (seenter_sym_ans != null && seenter_sym_ans != "" && seenter_sym_ans != "null") {
                    set_any_one = "set";
                } else {
                    set_any_one = "";
                    waring_popup("Please select answer in second symptoms");
                }
            }
            if (thenter_sym != null && thenter_sym != "" && thenter_sym != "null" && set_any_one != "") {
                if (thenter_sym_ans != null && thenter_sym_ans != "" && thenter_sym_ans != "null") {
                    set_any_one = "set";
                } else {
                    set_any_one = "";
                    waring_popup("Please select answer in third symptoms");
                }
            }
            if (foenter_sym != null && foenter_sym != "" && foenter_sym != "null" && set_any_one != "") {
                if (foenter_sym_ans != null && foenter_sym_ans != "" && foenter_sym_ans != "null") {
                    set_any_one = "set";
                } else {
                    set_any_one = "";
                    waring_popup("Please select answer in fourth symptoms");
                }
            }
            if (fienter_sym != null && fienter_sym != "" && fienter_sym != "null" && set_any_one != "") {
                if (fienter_sym_ans != null && fienter_sym_ans != "" && fienter_sym_ans != "null") {
                    set_any_one = "set";
                } else {
                    set_any_one = "";
                    waring_popup("Please select answer in fiveth symptoms");
                }
            }


            if (set_any_one == "set") {
                // alert(get_symt_ans + " : " + set_any_one);
                modal.style.display = "none";
            }
        } else if (others_answer == "No") {
            window.localStorage.setItem('others_click', 'set');
            var question_id = window.localStorage.getItem('current_ques_id');
            if (document.getElementById(parseInt(question_id, 10) + 1) != null) {
                var frenter_sym = document.getElementById(parseInt(question_id, 10) + 1).value = "";
                var seenter_sym = document.getElementById(parseInt(question_id, 10) + 2).valu = "";
                var thenter_sym = document.getElementById(parseInt(question_id, 10) + 3).value = "";
                var foenter_sym = document.getElementById(parseInt(question_id, 10) + 4).value = "";
                var fienter_sym = document.getElementById(parseInt(question_id, 10) + 5).value = "";

                set_symptomsans(parseInt(question_id, 10) + 1);
                set_symptomsans(parseInt(question_id, 10) + 2);
                set_symptomsans(parseInt(question_id, 10) + 3);
                set_symptomsans(parseInt(question_id, 10) + 4);
                set_symptomsans(parseInt(question_id, 10) + 5);
                for (var i = 1; i <= 5; i++) {
                    var key_qid = question_id + i;
                    var key_entersympt = key_qid + "text";
                    //   alert(key_qid);
                    var ans_select = window.localStorage.setItem(key_qid, "");
                    var entersympt_select = window.localStorage.setItem(key_entersympt, "");
            }
           
        }
            modal.style.display = "none";
        }

    }
}

function get_symptomsname(enter_symptoms, getvalue, question_id, current_select_sympt) {
    //alert(enter_symptoms+ getvalue+ question_id+ current_select_sympt);
    
       // var current_select_sympt = window.localStorage.getItem('current_select_sympt');
        var quest_syptoms_id = question_id + "~" + getvalue + "~" + "S" + "~" + "96" + "~" + enter_symptoms + ";";
        var key = current_select_sympt + "_" + question_id;
        var ans = question_id + getvalue;
        var en_symp_key = question_id + "text";
        
        window.localStorage.setItem(en_symp_key, enter_symptoms);
        window.localStorage.setItem(question_id, ans);
        window.localStorage.setItem(key, quest_syptoms_id);
      //  alert(en_symp_key + " " + enter_symptoms);
    
}

function set_symptomsans(qid) {
    window.localStorage.setItem(qid,"");
}
function get_symptomsans(qid) {
    return localStorage.getItem(qid);
}

popcancel.onclick = function () {
    var li = window.localStorage.getItem('current_select_sympt');
    var selectedsympt_id = "";
    //  alert(li);
    if (li != "Others") {
        selectedsympt_id = document.getElementById(li).style.backgroundColor = "";
    } else {
        window.localStorage.setItem('others_click', '');
        var question_id = window.localStorage.getItem('current_ques_id');
        if (document.getElementById(parseInt(question_id, 10) + 1) != null) {
          var frenter_sym = document.getElementById(parseInt(question_id, 10) + 1).value = "";
        var seenter_sym = document.getElementById(parseInt(question_id, 10) + 2).valu = "";
        var thenter_sym = document.getElementById(parseInt(question_id, 10) + 3).value = "";
        var foenter_sym = document.getElementById(parseInt(question_id, 10) + 4).value = "";
        var fienter_sym = document.getElementById(parseInt(question_id, 10) + 5).value = "";

        set_symptomsans(parseInt(question_id, 10) + 1);
        set_symptomsans(parseInt(question_id, 10) + 2);
        set_symptomsans(parseInt(question_id, 10) + 3);
        set_symptomsans(parseInt(question_id, 10) + 4);
        set_symptomsans(parseInt(question_id, 10) + 5);

        for (var i = 1; i <= 5; i++) {
            var key_qid = question_id + i;
            var key_entersympt = key_qid + "text";
            //   alert(key_qid);
            var ans_select = window.localStorage.setItem(key_qid, "");
            var entersympt_select = window.localStorage.setItem(key_entersympt, "");
        }
    }
        
        selectedsympt_id = document.getElementById(li).style.color = "";
    }

    var clickhead = window.localStorage.getItem('clickhead');
    var count = window.localStorage.getItem(clickhead);
    // alert(count + clickhead);
    var clicklicount = parseInt(count);
    window.localStorage.setItem(clickhead, clicklicount - 1);
    if (clicklicount - 1 == 0) {
        var aid = clickhead.replace(/\s/g, "");
        //   alert(aid);
        var heada_id = document.getElementById(aid);
        heada_id.style.color = "";
    }
    var clas = document.getElementById(li).parentElement;
    heada = clas.parentElement;
    count = window.localStorage.getItem(heada.textContent);
    clicklicount = parseInt(count);
    //alert(heada.textContent);
    if (clicklicount - 1 == 0) {
        $(heada).find('a').css('color', '');
    } else {
        window.localStorage.setItem(heada.textContent, clicklicount - 1);
    }
    var remove_text = "~" + li;
    var prv_text = window.localStorage.getItem('select_sympt');
    // alert(prv_text+" "+remove_text);
    var text = prv_text.replace(remove_text, "");
    window.localStorage.setItem('select_sympt', text);
    // alert(window.localStorage.getItem('select_sympt'));
    var quet_id_array = window.localStorage.getItem('current_ques_id');
    arr = quet_id_array.split(',');
    //alert(arr);
    for (var i = 0; i < quet_id_array.length; i++) {
        window.localStorage.setItem(arr[i], "");
        var key = li + "_" + arr[i];
        //  alert(key);
        localStorage.setItem(key, '');
    }
    modal.style.display = "none";

}





function getquestion(questionsid) {
    $('.model').remove();

    //alert(questionsid);

    var questions = "/api/v1/pain/painsymptom_questions_list";
    var typeUrl = locationUrl.concat(questions);
//alert(typeUrl);
    //var access_token = window.localStorage.getItem('access_token');
    var postRequest_data = ({
        access_token: access_token, question_type: questionsid
    });
    $.ajax({
        type: "POST",
        url: typeUrl,
        Accept: "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        dataType: "html",
        data: postRequest_data,
        //   ContentType: "text/Application; charset=utf-8",
        cache: false,                    // Use cache for better reponse times
        success: questionslist,
        error: function (xmlhttprequest, textstatus, errorthrown) {
            $(".loader").hide();
            waring_popup("Network error");
           
        }
    });
}

function questionslist(data) {
    // modal.style.display = "block";
    // alert(data);
    $(".loader").hide();
    var json = JSON.parse(data);
    var questionnames = json["data"];
    var current_select_sympt = window.localStorage.getItem('current_select_sympt');
    var quet_id_array;

    // alert(data);
    window.localStorage.setItem(current_select_sympt, questionnames.length);
    var qid_key = current_select_sympt + questionnames.length;
    for (i = 0; i < questionnames.length ; i++) {
        var question_name = questionnames[i]["question"];
        // alert(question_name);
        var symptom_term = questionnames[i]["symptom_term"];
        var question_type = questionnames[i]["question_type"];
        var question_id = questionnames[i]["id"];
        //alert(question_type+"hello");
        var header = "myModal";
        var content = "modal-content";
        //  alert(symptom_term);
        var modal_id = 'myModal' + question_type;
        //var strSubmitFunc = "applyButtonFunc()";
        //var btnText = "Just do it!";
        if (i == 0) {
            quet_id_array = question_id;
        } else {
            quet_id_array += "," + question_id;
        }
        window.localStorage.setItem('current_ques_id', quet_id_array);
        window.localStorage.setItem(qid_key, quet_id_array);
        doModal(modal_id, header, content, question_id, question_type, question_name, symptom_term, i);
    }

}

function waring_popup(message) {
    $('#pain_warning').text(message);
    $('#pain_warning').css('display', 'block');
    $("#dialog_message").dialog({
        modal: true,
        buttons: {
            Ok: function () {
                $(this).dialog("close");
                $('#pain_warning').text("");
                $('#pain_warning').css('display', 'none');
                //$(".loader").show();
                //$(".loader").fadeOut(10000);
            }
        }
    });
}

