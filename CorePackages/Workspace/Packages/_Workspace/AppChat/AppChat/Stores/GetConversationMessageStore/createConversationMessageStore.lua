local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local SignalsExperimental = require(parent.SignalsExperimental)
local createProxy = SignalsExperimental.createProxy

local Types = require(AppChat.MessageData.Types)
local SignalsMigrationConfig = require(AppChat.Flags.SignalsMigrationConfig)
local FFlagAppChatParseMessageTimestampsOnce = require(AppChat.Flags.FFlagAppChatParseMessageTimestampsOnce)
local parseIsoDateUnixMillis = require(AppChat.Utils.parseIsoDateUnixMillis)

local function keepSendingMessageStableKey(p, item)
	if
		p ~= nil
		and p.stableKey ~= nil
		and p.stableKey ~= p.id
		and (item.stableKey == nil or item.stableKey == item.id)
	then
		return Cryo.Dictionary.join(item, { stableKey = p.stableKey })
	end
	return item
end

local function getCreatedAtUnixMillis(p, p2) -- 2 equivalent calls inferred from this helper
	if p2 ~= nil and p2.created_at == p.created_at and p2.createdAtUnixMillis ~= nil then
		return p2.createdAtUnixMillis
	end
	return parseIsoDateUnixMillis(p.created_at)
end

local function withCreatedAtUnixMillis(p, p2)
	local v = {}
	local createdAtUnixMillis = getCreatedAtUnixMillis(p, p2) -- inferred equivalent call
	if createdAtUnixMillis ~= p.createdAtUnixMillis then
		v.createdAtUnixMillis = if createdAtUnixMillis == nil then Cryo.None else createdAtUnixMillis
	end

	local replies_to = p.replies_to
	if replies_to ~= nil then
		local replies_to2 = if p2 ~= nil then p2.replies_to else nil
		local createdAtUnixMillis2 = getCreatedAtUnixMillis(replies_to, replies_to2) -- inferred equivalent call
		if createdAtUnixMillis2 ~= replies_to.createdAtUnixMillis then
			v.replies_to = Cryo.Dictionary.join(replies_to, {
				createdAtUnixMillis = if createdAtUnixMillis2 == nil then Cryo.None else createdAtUnixMillis2,
			})
		end
	end

	if next(v) == nil then
		return p
	end
	return Cryo.Dictionary.join(p, v)
end

local function createConversationMessageStore()
	local proxy = createProxy({})

	local function getMessage(key: string, p)
		return proxy(p)[key]
	end

	local function upsertMessages(items)
		for k, item in items do
			if SignalsMigrationConfig.shouldUseViewRecyclerMessageList then
				item = keepSendingMessageStableKey(proxy[k], item)
			end
			if FFlagAppChatParseMessageTimestampsOnce then
				item = withCreatedAtUnixMillis(item, proxy[k])
			end
			proxy[k] = item
		end
	end

	local function updateMessage(key: string, p)
		local entry = proxy[key]
		if entry ~= nil then
			local joined = Cryo.Dictionary.join(entry, p)
			if FFlagAppChatParseMessageTimestampsOnce then
				joined = withCreatedAtUnixMillis(joined, entry)
			end
			proxy[key] = joined
		end
	end

	local function removeMessage(key: string)
		proxy[key] = nil
	end

	local function clear()
		for k in proxy do
			proxy[k] = nil
		end
	end

	return {
		messages = proxy,
		getMessage = getMessage,
		upsertMessages = upsertMessages,
		updateMessage = updateMessage,
		removeMessage = removeMessage,
		clear = clear,
	}
end

return createConversationMessageStore