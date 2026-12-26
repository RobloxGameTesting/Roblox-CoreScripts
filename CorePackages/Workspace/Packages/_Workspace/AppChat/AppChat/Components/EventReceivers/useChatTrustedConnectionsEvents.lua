local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local RealtimeDelivery = require(parent.RealtimeDelivery)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local React = require(parent.React)

local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local ConversationChannels = require(AppChat.Models.ConversationChannels)

local refreshConversationUnfilteredThreadsDetails = require(AppChat.Conversations.Thunks.refreshConversationUnfilteredThreadsDetails)
local reloadMessagesForConversations = require(AppChat.Conversations.Thunks.reloadMessagesForConversations)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local TrustedConnections = require(script.Parent.Constants).TrustedConnections
local TrustedConnectionsNotificationTypes = require(script.Parent.TrustedConnectionsNotificationTypes)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local ConversationModerationTypeChanged = require(AppChat.Conversations.Actions.ConversationModerationTypeChanged)
local Cryo = require(parent.Cryo)
local result = require(AppChat.Logger):new(script.Name)

local function useChatTrustedConnectionsEvents(p)
	local dispatch = useDispatch()
	local result2 = useSelector(function(p)
		return p.ChatAppReducer.Conversations
	end)

	local getConversationFromId = useGetConversationFromId(p.activeConversationId)
	local isInExperience = useIsInExperience()
	local localUserId = useLocalUserId()

	local callback = React.useCallback(function(p: string)
		if
			getConversationFromId
			and getConversationFromId.participants
			and getConversationFromId.type == ConversationChannels.Type.OneToOne
			and p
		then
			for _, participant in getConversationFromId.participants do
				if participant == p then
					dispatch(refreshConversationUnfilteredThreadsDetails(getConversationFromId.id, isInExperience))
					return
				end
			end
		end
	end, { dispatch, getConversationFromId, isInExperience })

	local callback2 = React.useCallback(function(p: string, p2: string)
		for _, v in result2 do
			if
				v.type == ConversationChannels.Type.OneToOne
				and v.participants
				and v.source == ConversationChannels.Source.Friends
				and Cryo.List.find(v.participants, p)
			then
				dispatch(ConversationModerationTypeChanged(v.id, p2))
				return
			end
		end
	end, { dispatch, result2 })

	local callback3 = React.useCallback(function(p: string)
		local list = {}
		for _, v in result2 do
			if v.participants and Cryo.List.find(v.participants, p) then
				table.insert(list, v.id)
			end
		end

		if #list == 0 then
			return
		end
		dispatch(reloadMessagesForConversations(list))
	end, { dispatch, result2 })

	RealtimeDelivery.useRealtimeNamespace(
		TrustedConnections.Namespace,
		function(data)
			result:debug(
				"Received Realtime Event " .. TrustedConnections.Namespace .. " -> Actor: " .. tostring(data.Actor)
					.. ", Target: " .. tostring(data.Target) .. ", EventType: " .. tostring(data.EventType)
			)

			local actor = tostring(data.Actor)
			local target = tostring(data.Target)

			local eventType = data.EventType

			if
				eventType == TrustedConnections.EventTypes.TrustedConnectionCreated
				or eventType == TrustedConnections.EventTypes.TrustedConnectionDeleted
			then
				local v = if actor == localUserId then target else actor

				if eventType == TrustedConnections.EventTypes.TrustedConnectionCreated then
					callback(v)
					callback2(v, ConversationChannels.ModerationType.TrustedComms)
				else
					callback2(v, ConversationChannels.ModerationType.Moderated)
				end
				callback3(v)
			elseif eventType == TrustedConnections.EventTypes.TrustedConnectionRequestSent then
				if actor ~= localUserId then
					callback(actor)
				else
					callback(target)
				end
			else
				result:debug("EventType: " .. tostring(eventType) .. " is not suppoprted.")
			end
		end,
		{
			localUserId,
			callback,
			callback2,
			callback3,
		}
	)
end

return useChatTrustedConnectionsEvents