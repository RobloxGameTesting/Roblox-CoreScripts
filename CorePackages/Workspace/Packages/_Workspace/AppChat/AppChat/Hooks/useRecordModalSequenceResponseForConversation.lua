local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useGetOneToOneFriendIdFromConversationId = require(AppChat.Hooks.useGetOneToOneFriendIdFromConversationId)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local AppChatNetworking = require(parent.AppChatNetworking)

return function(p: string?)
	local dispatch = useDispatch()
	local getConversationFromId = useGetConversationFromId(p)

	local getOneToOneFriendIdFromConversationId = useGetOneToOneFriendIdFromConversationId(p)

	return function(p2, p3, p4: string?, p5)
		if
			getConversationFromId
			and getConversationFromId.source == "friends"
			and getOneToOneFriendIdFromConversationId
		then
			return dispatch(AppChatNetworking.rodux.RecordModalSequenceResponse.API(
				p2,
				p3,
				p4,
				p5,
				nil,
				getOneToOneFriendIdFromConversationId
			))
		end

		return dispatch(
			AppChatNetworking.rodux.RecordModalSequenceResponse.API(
				p2,
				p3,
				p4,
				p5,
				p
			)
		)
	end
end