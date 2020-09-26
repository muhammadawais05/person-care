// JavaScript source code
var li_click;
var text = "";
var i = 0;
var clicklicount = 0;
var setname = "";
var setcount = 0;
var $li = $('.inner li').click(function () {
    var bg_color = this.style.background;
    var bg_color = document.getElementById(this.textContent).style.backgroundColor
  //  alert(bg_color);
    var clickhead = window.localStorage.getItem('clickhead');   
    $(this).parent().parent().find('a').css('color', '#ff0000');
    
    var clas = document.getElementById(this.textContent).parentElement;   
    var heada = clas.parentElement;
   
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
            //if (setname == "" || setname != heada.textContent) {
            //    setname = heada.textContent;
            //    setcount = 0;
            //    setcount++;
            //    window.localStorage.setItem(heada.textContent, setcount);
            //} else {
            //    setcount++;
            //    window.localStorage.setItem(heada.textContent, setcount);
            //}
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
            //if (setname == "" || setname != heada.textContent) {
            //    setname = heada.textContent;
            //    setcount = 0;
            //    setcount++;
            //    window.localStorage.setItem(heada.textContent, setcount);
            //} else {
            //    setcount++;
            //    window.localStorage.setItem(heada.textContent, setcount);
            //}
        }


    } else {
        $(this).css('background', '');
       
        count = window.localStorage.getItem(clickhead);
        clicklicount = parseInt(count);       
        window.localStorage.setItem(clickhead, clicklicount-1);
       // alert(clicklicount - 1);
        if (clicklicount - 1 == 0) {
            $(this).parent().parent().find('a').css('color', '');
           
        }
        count = window.localStorage.getItem(heada.textContent);
        clicklicount = parseInt(count);
      //  alert(clicklicount - 1);
        if (clicklicount - 1 == 0) {
            $(heada).find('a').css('color', '');
        } else {
            window.localStorage.setItem(heada.textContent, clicklicount - 1);
        }
        var remove_text = "~" + this.textContent;
        var prv_text = window.localStorage.getItem('select_sympt');
        //alert(prv_text);
        text = prv_text.replace(remove_text, "");
        window.localStorage.setItem('select_sympt', text);
   
    }


});