local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Dash = require(parent.Dash)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local Reactions = require(parent.Reactions)
local Signals = require(parent.Signals)

local GetEmojiSetsStore = require(AppChat.Stores.GetEmojiSetsStore)
local applyPendingReaction = require(script.Parent.applyPendingReaction)
local createMessageReactionsStore = require(script.Parent.Parent.GetMessageReactionsStore.createMessageReactionsStore)

local v = {}
local v2 = {}

local function areReactorsEqual(data, item)
	local v = if data.reactions_page then data.reactions_page.reactors else v2
	local v3 = if item.reactions_page then item.reactions_page.reactors else v2
	return #v == #v3 and Dash.all(v, function(p, key: number): boolean
		local entry = v3[key]
		return p.user_id == entry.user_id and p.reacted_at == entry.reacted_at
	end)
end

local function areReactionListsEqual(list, list2)
	return #list == #list2 and Dash.all(list, function(data, key: number)
		local item = list2[key]
		return data.emote_id == item.emote_id
			and data.count == item.count
			and data.has_user_reacted == item.has_user_reacted
			and areReactorsEqual(data, item)
	end)
end

local function createMessageReactionsViewModelStore(p)
	local dict = {}
	local dict2 = {}
	local dict3 = {}

	local function getDisplayReactions(key: string) -- 1 equivalent call inferred from this helper
		local entry = dict[key]
		if entry ~= nil then
			return entry
		end

		local computed = Signals.createComputed(function(p2)
			local messageReactions = p.getMessageReactions(key, p2)
			if messageReactions == nil then
				return v
			end
			local currentUserId = tonumber(LocalUserIdStore.getCurrentUserId(p2))
			return applyPendingReaction(messageReactions, currentUserId)
		end, areReactionListsEqual)

		dict[key] = computed
		return computed
	end

	local function getReactionCounts(key: string) -- 1 equivalent call inferred from this helper
		local entry = dict2[key]
		if entry ~= nil then
			return entry
		end
		local displayReactions = getDisplayReactions(key) -- inferred equivalent call
		local computed = Signals.createComputed(function(p)
			local emojiSetsStore = GetEmojiSetsStore(p)
			local byReactionType = {}
			local flag = false
			for _, v in displayReactions(p) do
				local reactionType = emojiSetsStore.getReactionType(v.emote_id, p)
				if reactionType ~= nil and v.count > 0 then
					byReactionType[reactionType] = (byReactionType[reactionType] or 0) + v.count
					flag = true
				end
			end
			return if flag then byReactionType else nil
		end, Dash.shallowEqual)

		dict2[key] = computed
		return computed
	end

	local function getHasReactions(key: string)
		local entry = dict3[key]
		if entry ~= nil then
			return entry
		end
		local reactionCounts = getReactionCounts(key) -- inferred equivalent call
		local computed = Signals.createComputed(function(p)
			return reactionCounts(p) ~= nil
		end)

		dict3[key] = computed
		return computed
	end

	local function evictMessages(items)
		for _, item in items do
			dict[item] = nil
			dict2[item] = nil
			dict3[item] = nil
		end
	end

	return {
		getDisplayReactions = getDisplayReactions,
		getReactionCounts = getReactionCounts,
		getHasReactions = getHasReactions,
		evictMessages = evictMessages,
	}
end

return createMessageReactionsViewModelStore