loadedEvents = {}

handleFirebaseEvent = (snapshot, eventName) ->
  if loadedEvents[eventName]
    if snapshot.val()
      $.ajax
        url: '/dashboard/refresh_' + eventName
        type: 'GET'
        dataType: 'script'

  else
    loadedEvents[eventName] = true

addFirebaseEventListner = (eventUrl, eventName) ->
  wallUpdateRef = firebase.database().ref(eventUrl)
  wallUpdateRef.on 'value', (snaphot) ->
    handleFirebaseEvent(snaphot, eventName)

$(document).on 'turbolinks:load', ->
  addFirebaseEventListner('forum_update', 'forum')

  notoficationToken = $('#patientWall').data('notoficationToken')
  if notoficationToken
    addFirebaseEventListner('wall_update/' + notoficationToken, 'wall')
