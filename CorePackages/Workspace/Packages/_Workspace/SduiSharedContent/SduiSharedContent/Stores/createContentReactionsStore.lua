local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local DataHydration = require(parent.DataHydration)
local ContentReactionsStoreTypes = require(script.Parent.ContentReactionsStoreTypes)

local function areReactionsEqual(serverReaction, serverReaction2): boolean -- 1 equivalent call inferred from this helper
	return serverReaction.emoteId == serverReaction2.emoteId
		and serverReaction.reactionType == serverReaction2.reactionType
		and serverReaction.reactionCount == serverReaction2.reactionCount
		and serverReaction.hasUserAppliedReaction == serverReaction2.hasUserAppliedReaction
end

local function areReactionListsEqual(serverReactions, serverReactions2): boolean
	if #serverReactions ~= #serverReactions2 then
		return false
	end
	for k, serverReaction in serverReactions do
		if not areReactionsEqual(serverReaction, serverReactions2[k]) then -- inferred equivalent call
			return false
		end
	end
	return true
end

local function isSettledOnServer(serverReactions, reaction): boolean -- 1 equivalent call inferred from this helper
	for _, serverReaction in serverReactions do
		if serverReaction.emoteId == reaction.emoteId then
			return serverReaction.hasUserAppliedReaction == reaction.hasUserAppliedReaction
		end
	end
	return not reaction.hasUserAppliedReaction
end

local function reconcile(storedReactions, serverReactions)
	if storedReactions == nil then
		return {
			serverReactions = serverReactions,
			emotes = {},
		}
	end
	if areReactionListsEqual(storedReactions.serverReactions, serverReactions) then
		return storedReactions
	end

	local emotes = {}
	for k, emote in storedReactions.emotes do
		if emote.isPending then
			emotes[k] = {
				reaction = emote.reaction,
				restore = nil,
				isPending = true,
				addedAt = emote.addedAt,
			}
		end
	end
	return {
		serverReactions = serverReactions,
		emotes = emotes,
	}
end

local function resolve(p)
	local reactions = {}
	local emoteIdSet = {}
	for _, serverReaction in p.serverReactions do
		emoteIdSet[serverReaction.emoteId] = true
		local emote = p.emotes[serverReaction.emoteId]
		table.insert(reactions, if emote then emote.reaction else serverReaction)
	end

	local emotes = {}
	for k, emote in p.emotes do
		if not emoteIdSet[k] and emote.reaction.hasUserAppliedReaction then
			table.insert(emotes, emote)
		end
	end
	table.sort(emotes, function(a, b)
		return a.addedAt < b.addedAt
	end)
	for _, emote in emotes do
		table.insert(reactions, emote.reaction)
	end
	return reactions
end

local function getNextAddedAt(emotes) -- 1 equivalent call inferred from this helper
	local maxValue = 1
	for _, emote in emotes do
		maxValue = math.max(maxValue, emote.addedAt + 1)
	end
	return maxValue
end

local function applyReaction(p, restore, reaction)
	local emoteId = reaction.emoteId
	local emote = p.emotes[emoteId]
	local clone = table.clone(p.emotes)
	clone[emoteId] = {
		reaction = reaction,
		restore = restore,
		isPending = true,
		addedAt = if emote then emote.addedAt else getNextAddedAt(p.emotes), -- inferred equivalent call
	}
	return {
		serverReactions = p.serverReactions,
		emotes = clone,
	}
end

local function settleReaction(storedReactions, emoteId: string, flag: boolean)
	local emote = storedReactions.emotes[emoteId]
	if emote == nil or not emote.isPending then
		return storedReactions
	end

	local reaction = if flag then emote.reaction else emote.restore
	if flag and emote.restore == nil and isSettledOnServer(storedReactions.serverReactions, emote.reaction) then -- inferred equivalent call
		reaction = nil
	end
	local clone = table.clone(storedReactions.emotes)
	if reaction then
		clone[emoteId] = {
			reaction = reaction,
			restore = nil,
			isPending = false,
			addedAt = emote.addedAt,
		}
	else
		clone[emoteId] = nil
	end
	return {
		serverReactions = storedReactions.serverReactions,
		emotes = clone,
	}
end

local function createContentReactionsStore()
	local dataCache = DataHydration.createDataCache()

	local function getContentReactions(p: string) -- 1 equivalent call inferred from this helper
		return (dataCache.getItem(p))
	end

	local function getStoredReactions(p: string) -- 5 equivalent calls inferred from this helper
		return getContentReactions(p).data(false) -- inferred equivalent call
	end

	local function getReactions(p: string, serverReactions)
		local storedReactions = getStoredReactions(p) -- inferred equivalent call
		if storedReactions == nil then
			return serverReactions
		end
		return resolve(reconcile(storedReactions, serverReactions))
	end

	local function isReactionPending(p: string, key: string)
		local storedReactions = getStoredReactions(p) -- inferred equivalent call
		local emote = if storedReactions then storedReactions.emotes[key] else nil
		return emote ~= nil and emote.isPending
	end

	local function reconcileReactions(p: string, serverReactions)
		local storedReactions = getStoredReactions(p) -- inferred equivalent call
		if storedReactions then
			local result = reconcile(storedReactions, serverReactions)
			if result ~= storedReactions then
				dataCache.replaceItem(p, result)
			end
		end
	end

	local function settle(p: string, emoteId: string, flag: boolean) -- 2 equivalent calls inferred from this helper
		local storedReactions = getStoredReactions(p) -- inferred equivalent call
		if storedReactions then
			dataCache.replaceItem(p, settleReaction(storedReactions, emoteId, flag))
		end
	end

	local function updateReaction(p: string, serverReactions, restore, reaction, object)
		local emoteId = reaction.emoteId
		dataCache.replaceItem(
			p,
			applyReaction(reconcile(getStoredReactions(p), serverReactions), restore, reaction) -- inferred equivalent call
		)

		object:andThen(function()
			settle(p, emoteId, true) -- inferred equivalent call
		end, function()
			settle(p, emoteId, false) -- inferred equivalent call
		end)
	end

	return {
		getContentReactions = getContentReactions,
		getReactions = getReactions,
		isReactionPending = isReactionPending,
		reconcileReactions = reconcileReactions,
		updateReaction = updateReaction,
		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

return createContentReactionsStore