local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Players = game:GetService("Players")

local AppChatNetworking = require(parent.AppChatNetworking)
local DataHydration = require(parent.DataHydration)
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)

local result = require(AppChat.Logger):new(script.Name)
local getResponseBody = require(AppChat.Stores.Ingestion.getResponseBody)
local serializeChatTimeoutRange = require(AppChat.Utils.serializeChatTimeoutRange)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local v = { status = "none" }

local function getLocalPlayerUserId() -- 2 equivalent calls inferred from this helper
	local userId = if Players.LocalPlayer then Players.LocalPlayer.UserId else nil
	return if userId ~= nil and userId > 0 then userId else nil
end

local function toTimeoutStatus(timeout_range) -- 2 equivalent calls inferred from this helper
	local result = serializeChatTimeoutRange(timeout_range)
	return {
		status = "active",
		endTimestamp = result.endTimestamp,
		decisionEventId = timeout_range.decision_event_id,
		duration = result.duration or 0,
		requiresAcknowledgement = result.requiresAcknowledgement,
	}
end

local function mapResponseToStatuses(p, p2)
	local responseBody = getResponseBody(p)
	local v2
	if p2.includeUser then
		v2 = if responseBody and responseBody.user_timeout_range
			then toTimeoutStatus(responseBody.user_timeout_range) -- inferred equivalent call
			else v
	end

	local result = {}
	local conversationIdSet = {}

	for _, conversationId in p2.conversationIds do
		conversationIdSet[conversationId] = true
		result[conversationId] = v
	end

	if responseBody and responseBody.conversation_timeout_ranges then
		for _, conversation_timeout_range in responseBody.conversation_timeout_ranges do
			if conversationIdSet[conversation_timeout_range.id] then
				result[conversation_timeout_range.id] = toTimeoutStatus(conversation_timeout_range.timeout_range) -- inferred equivalent call
			end
		end
	end

	return v2, result
end

local function createChatModerationStatusDataHydrationStore()
	local dataCache = DataHydration.createDataCache()
	local dataCache2 = DataHydration.createDataCache()

	local count = 0
	local v2
	local dict = {}

	local dataResolver = DataHydration.createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		queueProcessDelaySec = 0,
		replaceItems = true,
		logError = function(message)
			result:warning(`Failed to fetch local-user chat moderation status: {tostring(message)}`)
		end,
		fetchFn = function()
			return AppChatNetworking.http.GetChatModerationStatuses(nil, nil):andThen(function(p)
				local mappedResponse = mapResponseToStatuses(p, {
					includeUser = true,
					conversationIds = {},
				})
				return mappedResponse
			end)
		end,
	})

	local dataResolver2 = DataHydration.createDataResolver({
		cache = dataCache2,
		queueProcessDelaySec = 0,
		replaceItems = true,
		logError = function(message)
			result:warning(`Failed to fetch conversation chat moderation status: {tostring(message)}`)
		end,
		fetchFn = function(items)
			local conversationIds = {}
			for conversationId in items do
				table.insert(conversationIds, conversationId)
			end

			return AppChatNetworking.http.GetChatModerationStatuses(nil, conversationIds):andThen(function(p)
				local _, result = mapResponseToStatuses(p, {
					includeUser = false,
					conversationIds = conversationIds,
				})
				return result
			end)
		end,
	})

	local function ingestResponse(a, b) -- 1 equivalent call inferred from this helper
		local mappedResponse, result = mapResponseToStatuses(a, b)
		if mappedResponse then
			dataCache.replaceItem("__local_user__", mappedResponse)
		end
		if next(result) then
			dataCache2.replaceItems(result)
		end
	end

	local function releaseRefreshOwnership(p: number, items) -- 2 equivalent calls inferred from this helper
		if v2 == p then
			v2 = nil
		end

		for _, item in items do
			if dict[item] == p then
				dict[item] = nil
			end
		end
	end

	local function refreshStatuses(p)
		count += 1
		v2 = count

		local v = count
		local localPlayerUserId = getLocalPlayerUserId() -- inferred equivalent call
		local clone = if p then table.clone(p) else {}
		for _, key in clone do
			dict[key] = v
		end

		local promise = AppChatNetworking.http.GetChatModerationStatuses(nil, p)
			:andThen(function(p)
				if localPlayerUserId == getLocalPlayerUserId() then -- inferred equivalent call
					local conversationIds = {}
					for _, conversationId in clone do
						if dict[conversationId] == v then
							table.insert(conversationIds, conversationId)
						end
					end

					ingestResponse(p, { -- inferred equivalent call
						includeUser = v2 == v,
						conversationIds = conversationIds,
					})
				end

				return p
			end)

		local function onSuccess(p)
			releaseRefreshOwnership(v, clone) -- inferred equivalent call
			return p
		end

		local function onFailure(err)
			releaseRefreshOwnership(v, clone) -- inferred equivalent call
			return Promise.reject(err)
		end

		return promise:andThen(onSuccess, onFailure)
	end

	return {
		getUserStatus = function()
			return dataResolver.getAndFetchItem("__local_user__")
		end,
		getCachedUserStatus = function()
			return dataCache.getItem("__local_user__")
		end,
		getConversationStatus = function(p: string)
			return dataResolver2.getAndFetchItem(p)
		end,
		getCachedConversationStatus = function(p: string)
			return dataCache2.getItem(p)
		end,
		ingestResponse = ingestResponse,
		refreshStatuses = refreshStatuses,
		setConversationStatusNone = function(conversationStatusNone: string)
			dataCache2.replaceItem(conversationStatusNone, v)
		end,
		clear = function()
			if FFlagAppChatReactiveFeatureRestrictions then
				v2 = nil
				table.clear(dict)
			end
			dataResolver.clear()
			dataResolver2.clear()
		end,
	}
end

local currentChatModerationStatusDataHydrationStore

local function GetChatModerationStatusDataHydration(_)
	local currentChatModerationStatusDataHydrationStore2 = currentChatModerationStatusDataHydrationStore
	if currentChatModerationStatusDataHydrationStore2 ~= nil then
		return currentChatModerationStatusDataHydrationStore2
	end
	local chatModerationStatusDataHydrationStore = createChatModerationStatusDataHydrationStore()
	currentChatModerationStatusDataHydrationStore = chatModerationStatusDataHydrationStore
	return chatModerationStatusDataHydrationStore
end

return GetChatModerationStatusDataHydration