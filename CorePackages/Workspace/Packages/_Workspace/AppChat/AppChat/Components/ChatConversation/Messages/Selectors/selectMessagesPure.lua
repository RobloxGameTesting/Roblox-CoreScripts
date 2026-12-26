local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local getDeepValue = require(AppChat.Utils.getDeepValue)
local Cryo = require(parent.Cryo)
local messageSortPredicate = require(AppChat.Components.ChatConversation.Utils.messageSortPredicate)
local filterForLinksWithPolicy = require(AppChat.Components.ChatConversation.Utils.filterForLinksWithPolicy)
local populateMessageWithState = require(AppChat.Conversations.populateMessageWithState)
local AppChatNetworking = require(parent.AppChatNetworking)

local function selectMessagesPure(data, data2)
	local conversation = data.conversation

	if not conversation then
		return {
			itemList = {},
			previousMessagesState = data2.previousMessagesState,
			previousSendingMessagesState = data2.previousSendingMessagesState,
			previousMessagesResult = data2.previousMessagesResult,
		}
	end

	local messages = conversation.messages
	local sendingMessages = conversation.sendingMessages
	local conversationId = data.conversationId
	local entry = data2.previousMessagesState[conversationId]
	local entry2 = data2.previousSendingMessagesState[conversationId]
	local itemList = data2.previousMessagesResult[conversationId]

	if not messages then
		return {
			itemList = itemList or {},
			previousMessagesState = data2.previousMessagesState,
			previousSendingMessagesState = data2.previousSendingMessagesState,
			previousMessagesResult = data2.previousMessagesResult,
		}
	end

	if messages == entry and sendingMessages == entry2 then
		return {
			itemList = itemList or {},
			previousMessagesState = data2.previousMessagesState,
			previousSendingMessagesState = data2.previousSendingMessagesState,
			previousMessagesResult = data2.previousMessagesResult,
		}
	end

	local deepValue = getDeepValue(messages, "values")
	local deepValue2 = if sendingMessages then getDeepValue(sendingMessages, "values") else {}
	deepValue = Cryo.Dictionary.join(deepValue, deepValue2)
	local sorted = Cryo.List.sort(Cryo.Dictionary.values(deepValue), messageSortPredicate)

	local list = {}

	for i, v in sorted do
		local flag = not not deepValue2[v.id]
		local result = filterForLinksWithPolicy(v)
		for j, v2 in result do
			local v3 = result[j + 1] or sorted[i + 1]

			local v4 = {
				Users = data.Users,
				LocalUserId = data.localUserId,
			}
			local result2 = populateMessageWithState(
				v4,
				v2,
				v.id,
				conversation,
				list[#list],
				flag,
				v3
			)

			local stableKey = result2.stableKey or result2.messageId

			result2.stable_key = `{stableKey}_{j}`

			table.insert(list, result2)
		end
	end

	local clone = table.clone(data2.previousMessagesState)
	local clone2 = table.clone(data2.previousSendingMessagesState)
	local clone3 = table.clone(data2.previousMessagesResult)

	clone[conversationId] = messages
	clone2[conversationId] = sendingMessages
	clone3[conversationId] = Cryo.List.reverse(list)

	return {
		itemList = clone3[conversationId],
		previousMessagesState = clone,
		previousSendingMessagesState = clone2,
		previousMessagesResult = clone3,
	}
end

return selectMessagesPure