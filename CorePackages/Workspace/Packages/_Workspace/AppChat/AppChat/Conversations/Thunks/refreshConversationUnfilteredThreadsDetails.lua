local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local result = require(AppChat.Logger):new(script.Name)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local AppChatNetworking = require(parent.AppChatNetworking)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local seedConversationTopModalFromRequest = require(AppChat.Sdui.seedConversationTopModalFromRequest)

return function(p: string, isInExperience: boolean?)
	return function(object)
		local state = object:getState()

		local deepValue2 = getDeepValue2(state, `ChatAppReducer.Conversations.{p}`)
		if not deepValue2 then
			result:warning(`refreshConversationUnfilteredThreadsDetails: Conversation {p} not found`)
			return
		end
		local v = p
		local localUserId = state.LocalUserId
		if deepValue2.source == "friends" then
			local otherParticipants = getOtherParticipants(deepValue2, localUserId)
			if #otherParticipants ~= 1 then
				result:warning(
					`refreshConversationUnfilteredThreadsDetails: Friends Conversation {p} has invalid number of participants {#otherParticipants}`
				)
				return
			end
			v = otherParticipants[1]
		end

		if deepValue2.source == "channels" or deepValue2.source == "friends" then
			local result2 = object:dispatch(AppChatNetworking.rodux.GetModalSequence.API({
				modalSequence = AppChatNetworking.Constants.ModalSequence.ConversationTopModal,
				isInExperience = isInExperience,
				conversationId = if deepValue2.source == "channels" then v else nil,
				friendId = if deepValue2.source == "friends" then v else nil,
			}))

			result2 = seedConversationTopModalFromRequest(result2, p)

			result2:catch(function(err)
				result:warning(
					`refreshConversationUnfilteredThreadsDetails: Error in GetModalSequence -> conversationTopModal request. Error: {tostring(err)}`
				)
			end)

			object:dispatch(AppChatNetworking.rodux.GetModalSequence.API({
				modalSequence = AppChatNetworking.Constants.ModalSequence.ConversationOverlay,
				isInExperience = isInExperience,
				conversationId = if deepValue2.source == "channels" then v else nil,
				friendId = if deepValue2.source == "friends" then v else nil,
			}))
				:catch(function(err)
					result:warning(
						`refreshConversationUnfilteredThreadsDetails: Error in GetModalSequence -> conversationOverlay request. Error: {tostring(err)}`
					)
				end)
		else
			result:warning(
				`refreshConversationUnfilteredThreadsDetails: Conversation {p} has invalid source {deepValue2.source}`
			)
		end
	end
end