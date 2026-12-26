local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)
local Promise = require(parent.Promise)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local ConversationRoduxSeed = require(AppChat.Utils.ConversationRoduxSeed)
local GetConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore)
local GetConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore)
local MessageStatus = require(AppChat.MessageData.Enums).MessageStatus
local ReconciledPushHistory = require(AppChat.Conversations.Actions.ReconciledPushHistory)
local result = require(AppChat.Logger):new(script.Name)

return function(key: string)
	return function(object)
		local function getConversation() -- 3 equivalent calls inferred from this helper
			local chatAppReducer = object:getState().ChatAppReducer
			return if chatAppReducer and chatAppReducer.Conversations then chatAppReducer.Conversations[key] else nil
		end

		local conversation = getConversation() -- inferred equivalent call

		if ConversationRoduxSeed.isFriendsPlaceholderConversation(key, conversation) then
			return nil
		end
		local conversationMessageListStore = GetConversationMessageListStore(false)
		local pushHistory = conversationMessageListStore.getPushHistory(key)
		if not pushHistory then
			return nil
		end
		local anchorId = pushHistory.anchorId
		if not anchorId then
			local orderedIds = conversationMessageListStore.getOrderedIds(key, false)
			local conversationMessageStore = GetConversationMessageStore(false)
			anchorId = if conversation then conversation.messages:GetIds()[1] else nil
			for i = #orderedIds, 1, -1 do
				local message = conversationMessageStore.getMessage(orderedIds[i], false)
				if message and message.status ~= MessageStatus.Pending and message.status ~= MessageStatus.Failed then
					anchorId = orderedIds[i]
					break
				end
			end

			pushHistory.anchorId = anchorId
		end
		local prepared = {}
		pushHistory.prepared = prepared

		return function()
			if
				pushHistory.prepared ~= prepared
				or not conversationMessageListStore.isCurrentPushHistory(key, pushHistory)
				or not getConversation() -- inferred equivalent call
			then
				return Promise.resolve()
			end

			pushHistory.prepared = nil

			local resume
			local next_cursorSet = {}
			local current_next_cursor, id, anchorId2
			local function isCurrent() -- 5 equivalent calls inferred from this helper
				return conversationMessageListStore.isCurrentPushHistory(key, pushHistory)
					and pushHistory.backfill ~= nil
					and pushHistory.backfill.resume == resume
					and getConversation() ~= nil -- inferred equivalent call
			end
			local function fetchPage(n: number) -- 1 equivalent call inferred from this helper
				return AppChatNetworking.http.GetConversationMessages(
					nil,
					key,
					current_next_cursor,
					FFlagAppChatEnableReactions
				)
					:andThen(function(p)
						if not isCurrent() then -- inferred equivalent call
							return
						end
						local responseBody = p.responseBody
						local reconciledPushHistory = ReconciledPushHistory(key, responseBody.messages, id)
						local messages = reconciledPushHistory.messages
						local message = messages[1]
						anchorId2 = anchorId2 or (if message then message.id else nil)
						local flag = anchorId == nil
						for _, message2 in messages do
							if message2.id == anchorId then
								flag = true
								break
							end
						end
						local message2 = messages[#messages]
						if message2 then
							object:dispatch(reconciledPushHistory)
							id = message2.id
						end

						local next_cursor = responseBody.next_cursor
						if not isCurrent() then -- inferred equivalent call
							return
						elseif flag or not next_cursor or next_cursor == "" then
							if anchorId2 and pushHistory.anchorId == anchorId then
								pushHistory.anchorId = anchorId2
							end
							pushHistory.backfill = nil
						elseif next_cursorSet[next_cursor] then
							pushHistory.backfill = nil
						else
							current_next_cursor = next_cursor
							next_cursorSet[next_cursor] = true
							if n > 1 then
								return fetchPage(n - 1)
							end
						end
						return nil
					end)
			end

			local debounce = false
			local function run(n: number)
				if debounce or not isCurrent() then -- inferred equivalent call
					return Promise.resolve()
				end
				debounce = true

				return fetchPage(n):catch(function(err) -- inferred equivalent call
					result:warning("Could not refresh message history after notification: {}", tostring(err))
				end)
					:finally(function()
						debounce = false
					end)
			end
			resume = function()
				return run(1)
			end
			pushHistory.backfill = {
				resume = resume,
				acceptHeadPage = function(p, list)
					if not anchorId2 or not table.find(list, anchorId2) or not isCurrent() then -- inferred equivalent call
						return
					end

					object:dispatch(ReconciledPushHistory(key, p, nil))
					if isCurrent() then -- inferred equivalent call
						pushHistory.anchorId = list[1]
						pushHistory.backfill = nil
					end
				end,
			}
			return run(3)
		end
	end
end