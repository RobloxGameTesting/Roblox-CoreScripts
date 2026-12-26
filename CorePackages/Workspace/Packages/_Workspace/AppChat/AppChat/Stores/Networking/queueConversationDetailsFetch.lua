local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Promise = require(parent.Promise)
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local FIntAppChatReactionsRefetchDebounceMs = require(AppChat.Flags.FIntAppChatReactionsRefetchDebounceMs)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local result = require(AppChat.Logger):new(script.Name)
local getResponseBody = require(AppChat.Stores.Ingestion.getResponseBody)
local ingestConversationListPage = require(AppChat.Stores.Ingestion.ingestConversationListPage)
local searchIntroducedConversationIds = require(AppChat.Stores.searchIntroducedConversationIds)
local getUnixTimestampMillis = require(AppChat.Utils.getUnixTimestampMillis)

local dict = {}

local function queueConversationDetailsFetch(key: string)
	local entry = dict[key]
	if entry ~= nil then
		return entry
	end

	local result2 = Promise.new(function(resolve)
		task.delay(FIntAppChatReactionsRefetchDebounceMs / 1000, resolve)
	end)
		:andThen(function()
			dict[key] = nil
			if GetConversationStore(false).getConversation(key, false) == nil then
				return nil
			end
			local v = { check_for_group_up = GetFFlagIsSquadEnabled() }
			return AppChatNetworking.http.GetConversations(nil, key, v):andThen(function(p)
				local conversationStore = GetConversationStore(false)
				local conversation = conversationStore.getConversation(key, false)
				if conversation == nil then
					return
				end
				local responseBody = getResponseBody(p)
				local conversation2
				if responseBody ~= nil and responseBody.conversations ~= nil then
					conversation2 = responseBody.conversations[1]
				end

				local unixTimestampMillis = getUnixTimestampMillis(if conversation2 ~= nil then conversation2.updated_at else nil)
					or 0

				local unixTimestampMillis2 = getUnixTimestampMillis(conversation.lastUpdated) or 0
				if searchIntroducedConversationIds.has(key) and unixTimestampMillis <= unixTimestampMillis2 then
					return
				end
				ingestConversationListPage.ingestConversationResponses(conversationStore, responseBody)
			end)
		end)
		:catch(function(err)
			result:warning(
				"Failed to fetch conversation details for conversationId: {}, error: {}",
				key,
				tostring(err)
			)
		end)
	dict[key] = result2
	return result2
end

return queueConversationDetailsFetch