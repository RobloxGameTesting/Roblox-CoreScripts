local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)

local v = {}

local function createMessageReactionsStore()
	local dataCache = DataHydration.createDataCache()

	local set = {}

	local function getMessageReactions(p: string, p2) -- 4 equivalent calls inferred from this helper
		return dataCache.getItem(p).data(p2)
	end

	local function hasMessageReactions(key: string): boolean -- 1 equivalent call inferred from this helper
		return set[key] ~= nil and getMessageReactions(key, false) ~= nil -- inferred equivalent call
	end

	local function ingestMessageReactions(items)
		local byId = {}
		for _, item in items do
			local messageReactions = getMessageReactions(item.id, false) -- inferred equivalent call
			byId[item.id] = {
				reactions = item.reactions or v,
				pending = if messageReactions then messageReactions.pending else nil,
			}
			set[item.id] = true
		end
		dataCache.replaceItems(byId)
	end

	local function setPendingReaction(key: string, pending)
		local messageReactions = getMessageReactions(key, false) -- inferred equivalent call
		if messageReactions == nil and pending == nil then
			return
		end
		dataCache.replaceItem(key, {
			reactions = if messageReactions then messageReactions.reactions else v,
			pending = pending,
		})
		set[key] = true
	end

	local function setConfirmedReactions(p: string, reactions)
		local messageReactions = getMessageReactions(p, false) -- inferred equivalent call
		if messageReactions == nil then
			return
		end
		dataCache.replaceItem(p, {
			reactions = reactions,
			pending = messageReactions.pending,
		})
	end

	local function evictMessageReactions(items)
		for _, item in items do
			if hasMessageReactions(item) then -- inferred equivalent call
				dataCache.replaceItem(item, nil)
			end
		end
	end

	return {
		getMessageReactions = getMessageReactions,
		hasMessageReactions = hasMessageReactions,
		ingestMessageReactions = ingestMessageReactions,
		setPendingReaction = setPendingReaction,
		setConfirmedReactions = setConfirmedReactions,
		evictMessageReactions = evictMessageReactions,
		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

return createMessageReactionsStore