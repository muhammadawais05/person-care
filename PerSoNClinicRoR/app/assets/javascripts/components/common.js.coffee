ready = ->

  $(".checkToggle").bootstrapToggle()
  $("#open_menu").click ->
    $("#sidebar-wrapper").toggleClass "nav-open"
  initPageSearch()
  initPageSearchforums()
  initInboxTextWrapper()
  initCloseMessage()
  initWallFilter()
  $(document).ajaxStop(->
    $(".spinner").remove()
    $('#content').fadeTo 50, 1
    return
  ).ajaxError (e, jqxhr, settings, exception) ->
    $(".spinner").remove()
    $('#content').fadeTo 50, 1
    return
  $(document).ajaxSend (r, s) ->
    spinnerInit()
    $('#content').fadeTo 50, 0.5
    return

$(document).ready(ready)
$(document).on('page:load', ready)



spinnerInit = ->
  opts =
    lines: 15
    length: 10
    width: 5
    radius: 15
    corners: 1
    rotate: 0
    color: '#000'
    speed: 1
    trail: 60
    shadow: false
    hwaccel: false
    className: 'spinner'
    zIndex: 2e9
    top: '50%'
    left: if $('#spinnerContainer').attr('data-mobile-view') then '60%' else '50%'
    visibility: true
  $('#spinnerContainer').after new Spinner(opts).spin().el
  return

$(document).on 'page:fetch', ->
  spinnerInit()
  $('#content').fadeTo 50, 0.5
  return

$(document).ready ->
  $('form').submit (event) ->
    spinnerInit()
    $('#content').fadeTo 50, 0.5
    return

$(document).on 'page:change', ->
  $('form').submit (event) ->
    spinnerInit()
    $('#content').fadeTo 50, 0.5
    return

$(document).on 'click', '.change-status-radio', ->
    user_id = $(this).data "itemid"
    status = $(this).data "status"
    $.post("/users/"+user_id+"/set_status.js", {_method: 'PUT', status: status});

@initPageSearch = ->
  typingTimer = ""                # timer identifier
  doneTypingInterval = 1000       # time in ms, 5 second for example
  enablesearchInterval = 2000
  $(".pagesearch").on "click", ->
    searchText = $(this).val().toLowerCase()
    searchDiv = $(this).attr('data-searchdiv')

    if searchDiv is "" or searchDiv is "undefined" or searchDiv is "null"
      $searchElement = $("#"+searchDiv+" .pagesearch_div")
    else
      $searchElement = $(".pagesearch_div")

    if searchText is ""
      $searchElement.show()
    else
      $searchElement.each ->
        if $(this).find(".pagesearch_text:contains('" + searchText + "')").length > 0
          $(this).show()
        else
          $(this).hide()

  $(".pagesearch").on "input", (e) ->
      searchText = $(this).val().toLowerCase()
      searchDiv = $(this).attr('data-searchdiv')

      if searchDiv is "" or searchDiv is "undefined" or searchDiv is "null"
        $searchElement = $("#"+searchDiv+" .pagesearch_div")
      else
        $searchElement = $(".pagesearch_div")

      if searchText is ""
        $searchElement.show()
      else
        $searchElement.each ->
          if $(this).find(".pagesearch_text:contains('" + searchText + "')").length > 0
            $(this).show()
            $('.add-modal-form-error').css 'display', 'none'
          else
            $('.add-modal-form-error').css 'display', 'block'
            $('.add-modal-form-error').text 'Patient not found'
            $(this).hide()

@initPageSearchforums = ->
  typingTimer = ""                # timer identifier
  doneTypingInterval = 1000       # time in ms, 5 second for example
  enablesearchInterval = 2000
  $(".pagesearchfourm").on "click", ->
    searchText = $(this).val().toLowerCase()
    searchDiv = $(this).attr('data-searchdiv')

    if searchDiv is "" or searchDiv is "undefined" or searchDiv is "null"
      $searchElement = $("#"+searchDiv+" .pagesearchfourm_div")
    else
      $searchElement = $(".pagesearchfourm_div")

    if searchText is ""
      $searchElement.show()
    else
      $searchElement.each ->
        if $(this).find(".pagesearchfourm_text:contains('" + searchText + "')").length > 0
          $(this).show()
        else
          $(this).hide()

  $(".pagesearchfourm").on "input", (e) ->
      searchText = $(this).val().toLowerCase()
      searchDiv = $(this).attr('data-searchdiv')

      if searchDiv is "" or searchDiv is "undefined" or searchDiv is "null"
        $searchElement = $("#"+searchDiv+" .pagesearchfourm_div")
      else
        $searchElement = $(".pagesearchfourm_div")

      if searchText is ""
        $searchElement.show()
      else
        $searchElement.each ->
          if $(this).find(".pagesearchfourm_text:contains('" + searchText + "')").length > 0
            $(this).show()
          else
            $(this).hide()


@initInboxTextWrapper = ->
  $('.text-wrapper').click ->
    $(this).fadeIn(200).toggleClass 'text-wrapper-expand'
    if $(this).siblings('.reply-btn-div').hasClass('hide')
      $(this).siblings('.reply-btn-div').removeClass 'hide'
    else
      $(this).siblings('.reply-btn-div').addClass 'hide'
    return

@initCloseMessage = ->
  $(".close-message").click ->
    item_id = $(this).data("itemid")
    $("#message-wrapper-"+item_id).click()

@highlightDiv = (div_id) ->
  $(div_id).css 'backgroundColor', 'hsl(60,100%,70%)'
  d = 2000
  i = 70
  while i <= 100
    d += 10
    ((ii, dd) ->
      setTimeout (->
        $(div_id).css 'backgroundColor', 'hsl(60,100%,' + ii + '%)'
        return
      ), dd
      return
    ) i, d
    i = i + 0.1

@scrollDiv = (parent_div, div_id, div_top) ->
  if parent_div
    parent_div = ", " + parent_div
    default_top = 184
  else
    default_top = 100
  $('html,body' + parent_div).animate { scrollTop: $(div_id).offset().top - div_top }, 'slow'

@initWallFilter = ->
  $('.wall-filter').click ->
    threat_level = $(this).data "filter"
    if threat_level == "all"
      $(".wall-item").removeClass("hide")
    else
      $(".wall-item").addClass("hide")
      $("."+threat_level).removeClass("hide")

@initReportDownload = ->
  $('.report_download_select').click ->
    item_value = $(this).attr("value")
    if item_value == "all_users"
      $("#specific_user_names").attr("value", "")
      $("#specific_user_names").attr("disabled", "disabled")
    else
      $("#specific_user_names").removeAttr("disabled")
