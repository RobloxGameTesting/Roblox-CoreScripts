local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local ApolloClient = require(VirtualEvents.Parent.ApolloClient)
local gql = ApolloClient.gql

local Requests = {}
Requests.GET_VIRTUAL_EVENT = gql(require(script.Parent.GetVirtualEvent))
Requests.UPDATE_RSVP_STATUS = gql(require(script.Parent.UpdateRsvpStatus))
Requests.NEVER_SHOW_NOTIFICATIONS_MODAL_AGAIN = gql(require(script.Parent.NeverShowNotificationModalAgain))
Requests.ENABLE_PUSH_NOTIFICATIONS = gql(require(script.Parent.EnablePushNotifications))
Requests.GET_EVENTS_FOR_EXPERIENCE = gql(require(script.Parent.VirtualEventsForExperience))

return Requests