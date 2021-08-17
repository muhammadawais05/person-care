loaded = false

handleEvent = (snapshot) ->
  if loaded
    if snapshot.val()
      console.log("loading data")
      $.ajax
        url: '/dashboard/refresh_wall'
        type: 'GET'
        dataType: 'script'

  else
    loaded = true

addWallListener = (notoficationToken) ->
  starCountRef = firebase.database().ref('wall_update/' + notoficationToken)
  starCountRef.on 'value', handleEvent


$(document).on 'turbolinks:load', ->
  notoficationToken = $('#patientWall').data('notoficationToken')
  if notoficationToken
    addWallListener(notoficationToken)
