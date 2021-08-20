loadedEvents = {}

paramsFn = ->
  return {}

forumParams = ->
  idParts = $('#all').children('.pagesearchfourm_div:first-child').attr('id').split('_')
  id = idParts[idParts.length - 1]

  return { id: id }

handleFirebaseEvent = (snapshot, eventName, params) ->
  if loadedEvents[eventName]
    if snapshot.val()
      $.ajax
        url: '/dashboard/refresh_' + eventName
        type: 'GET'
        dataType: 'script'
        global: false,
        data: params()

  else
    loadedEvents[eventName] = true

addFirebaseEventListner = (eventUrl, eventName, params=paramsFn) ->
  wallUpdateRef = firebase.database().ref(eventUrl)
  wallUpdateRef.on 'value', (snaphot) ->
    handleFirebaseEvent(snaphot, eventName, params)

$(document).on 'turbolinks:load', ->
  addFirebaseEventListner('forum_update', 'forum', forumParams)

  notoficationToken = $('#patientWall').data('notoficationToken')
  if notoficationToken
    addFirebaseEventListner('wall_update/' + notoficationToken, 'wall')
