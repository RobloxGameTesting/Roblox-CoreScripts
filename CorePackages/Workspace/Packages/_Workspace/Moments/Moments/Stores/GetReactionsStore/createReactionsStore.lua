local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local Cryo = require(parent.Cryo)
local debounce = require(parent.Dash).debounce

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsTypes = require(parent.MomentsTypes)
local ReactionAction = require(Moments.Enums.ReactionAction)
local MomentsGetMomentsReactionsStore = require(parent.DataHydration.MomentsGetMomentsReactionsStore)
local MomentsResolveEmoteId = require(parent.DataHydration.MomentsResolveEmoteId)
local FFlagMomentsReactToFeedItemV2 = require(Moments.Flags.FFlagMomentsReactToFeedItemV2)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local ReactionType = MomentsTypes.Enums.ReactionType

local v = {}

local function createReactionsStore(options)
	local options2 = options or {}
	local momentsReactionsStore = if options2.momentsReactionsStore ~= nil
		then options2.momentsReactionsStore
		else MomentsGetMomentsReactionsStore(false)
	local debounce2 = options2.debounce or debounce

	local signal, fn = createSignal({})
	local dict = {}
	local dict2 = {}
	local dict3 = {}
	local dict4 = {}

	local byEntityId = {}
	local byEntityId2 = {}

	local count = 0

	local function getReactions(key: string, p) -- 7 equivalent calls inferred from this helper
		return signal(p or false)[key] or v
	end

	local function getReactionsForMoment(key: string)
		if dict[key] == nil then
			dict[key] = createComputed(function(p)
				return getReactions(key, p) -- inferred equivalent call
			end)
		end
		return dict[key]
	end

	local function getUserReactionForMoment(key: string)
		if dict2[key] == nil then
			dict2[key] = createComputed(function(p)
				return getReactions(key, p).userReaction -- inferred equivalent call
			end)
		end

		return dict2[key]
	end

	local function getTotalReactionCountForMoment(key: string)
		if dict3[key] == nil then
			dict3[key] = createComputed(function(p)
				local sum = 0
				local reactions = getReactions(key, p) -- inferred equivalent call

				for _, key2 in ReactionType do
					sum += reactions[key2] or 0
				end
				return sum
			end)
		end
		return dict3[key]
	end

	local function getIndividualReactionCountsForMoment(key: string)
		if dict4[key] == nil then
			dict4[key] = createComputed(function(p)
				local reactions = getReactions(key, p) -- inferred equivalent call
				local result = {}

				for _, reaction in ReactionType do
					local count = reactions[reaction]
					if count ~= nil and count > 0 then
						table.insert(result, {
							reaction = reaction,
							count = count,
						})
					end
				end
				table.sort(result, function(a, b): boolean
					if a.count ~= b.count then
						return a.count > b.count
					end

					return a.reaction < b.reaction
				end)
				return result
			end)
		end
		return dict4[key]
	end

	local function setBatchReactionCounts(items)
		local result = signal(false)
		local clone = table.clone(result)
		for k, item in items do
			local entry = result[k]

			if entry ~= nil and entry.userReaction ~= nil and item.userReaction == nil then
				local clone2 = table.clone(item)
				local userReaction = entry.userReaction
				clone2.userReaction = userReaction
				clone2[userReaction] = math.max(item[userReaction] or 0, entry[userReaction] or 0)
				clone[k] = clone2
			else
				clone[k] = item
			end
		end
		fn(clone)
	end

	local function setReactions(key: string, options)
		fn((Cryo.Dictionary.union(signal(false), {
			[key] = options or {},
		})))
	end

	local function clear()
		count += 1
		table.clear(byEntityId)
		table.clear(byEntityId2)
		fn({})
		table.clear(dict)
		table.clear(dict2)
		table.clear(dict3)
		table.clear(dict4)
	end

	local function updateReaction(data)
		local action = data.action
		local reaction = data.reaction
		local momentId = data.momentId

		local result = signal(false)
		local v = result[momentId] or {}
		local userReaction = v.userReaction

		if action == ReactionAction.Unreact and userReaction then
			v = Cryo.Dictionary.join(v, {
				[userReaction] = math.max((v[userReaction] or 0) - 1, 0),
				userReaction = Cryo.None,
			})
		end

		if action == ReactionAction.Switch and userReaction and reaction ~= nil then
			v = Cryo.Dictionary.join(v, {
				[userReaction] = math.max((v[userReaction] or 0) - 1, 0),
				[reaction] = math.max((v[reaction] or 0) + 1, 1),
				userReaction = reaction,
			})
		end

		if action == ReactionAction.React and not userReaction and reaction ~= nil then
			v = Cryo.Dictionary.join(v, {
				[reaction] = math.max((v[reaction] or 0) + 1, 1),
				userReaction = reaction,
			})
		end

		fn((Cryo.Dictionary.union(result, { [momentId] = v })))
	end

	local function postReactToFeedItemV2(data)
		local emojis = if momentsReactionsStore.getEmojis ~= nil then momentsReactionsStore.getEmojis(false) else {}
		local reactToFeedItemV2 = momentsReactionsStore.reactToFeedItemV2
		assert(reactToFeedItemV2 ~= nil, "expected reactToFeedItemV2 when FFlagMomentsReactToFeedItemV2 is on")
		return reactToFeedItemV2({
			feedItemId = data.feedItemId,
			reactionType = data.reactionType,
			emoteId = MomentsResolveEmoteId.resolveEmoteIdForReaction(emojis, data.reactionType),
			feedSessionId = data.feedSessionId,
		})
	end

	local function postReactionRequest(data) -- 1 equivalent call inferred from this helper
		if FFlagMomentsReactToFeedItemV2 then
			return postReactToFeedItemV2(data)
		end
		return momentsReactionsStore.reactToFeedItem(data)
	end

	local function flushSync(entityId: string, feedItemId: string, entityType: string, feedSessionId: string?)
		local entry = byEntityId[entityId]
		local reaction = if entry ~= nil then entry.reaction else nil
		local userReaction = getReactions(entityId).userReaction -- inferred equivalent call
		if userReaction == reaction then
			return
		end

		local reactionType = if userReaction ~= nil then userReaction else reaction

		local v = { reaction = userReaction }
		byEntityId[entityId] = v

		local result = postReactionRequest({ -- inferred equivalent call
			feedItemId = feedItemId,
			entityType = entityType,
			entityId = entityId,
			reactionType = reactionType,
			feedSessionId = feedSessionId,
		})
		if type(result) == "table" and result.catch ~= nil then
			result:catch(function() end)
		end
	end

	local function seedSyncBaseline(entityId: string) -- 2 equivalent calls inferred from this helper
		if byEntityId[entityId] == nil then
			byEntityId[entityId] = { reaction = getReactions(entityId).userReaction } -- inferred equivalent call
		end
	end

	local function scheduleSync(data) -- 2 equivalent calls inferred from this helper
		local entityId = data.entityId
		local fn = byEntityId2[entityId]
		if fn == nil then
			local thisCount = count
			fn = debounce2(function(feedItemId: string, entityType: string, feedSessionId: string?)
				if thisCount ~= count then
					return
				end
				flushSync(entityId, feedItemId, entityType, feedSessionId)
			end, 0.5)
			byEntityId2[entityId] = fn
		end
		fn(data.feedItemId, data.entityType, data.feedSessionId)
	end

	local function reactToFeedItem(data)
		local userReaction = getReactions(data.entityId).userReaction -- inferred equivalent call
		seedSyncBaseline(data.entityId) -- inferred equivalent call
		updateReaction({
			action = if userReaction ~= nil and userReaction ~= data.reactionType
				then ReactionAction.Switch
				else ReactionAction.React,
			momentId = data.entityId,
			reaction = data.reactionType,
		})
		scheduleSync(data) -- inferred equivalent call

		return nil
	end

	local function removeFeedItemReaction(data)
		seedSyncBaseline(data.entityId) -- inferred equivalent call
		updateReaction({
			action = ReactionAction.Unreact,
			momentId = data.entityId,
			reaction = data.reactionType,
		})
		scheduleSync(data) -- inferred equivalent call

		return nil
	end

	return {
		getReactionsByMomentId = signal,
		getReactions = getReactions,
		getReactionsForMoment = getReactionsForMoment,
		getUserReactionForMoment = getUserReactionForMoment,
		getTotalReactionCountForMoment = getTotalReactionCountForMoment,
		getIndividualReactionCountsForMoment = getIndividualReactionCountsForMoment,
		setBatchReactionCounts = setBatchReactionCounts,
		setReactions = setReactions,
		clear = clear,
		updateReaction = updateReaction,
		reactToFeedItem = reactToFeedItem,
		removeFeedItemReaction = removeFeedItemReaction,
	}
end

return createReactionsStore