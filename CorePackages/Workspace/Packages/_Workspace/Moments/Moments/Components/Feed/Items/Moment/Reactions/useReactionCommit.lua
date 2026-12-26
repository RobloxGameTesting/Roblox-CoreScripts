local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local MomentContext = require(script.Parent.Parent.MomentContext)
local ReactionEffectsContext = require(script.Parent.ReactionEffectsContext)
local reactionTruthTable = require(script.Parent.reactionTruthTable)
local SignalActionType = require(Moments.Enums.SignalActionType)
local useFeedOptional = require(Moments.Components.Feed.FeedContext).useFeedOptional
local FFlagMomentsFeedHeartReactions = require(Moments.Flags.FFlagMomentsFeedHeartReactions)
local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)

local applyReactionTrigger =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.applyReactionTrigger) else nil

local ReactionTrigger = if FFlagMomentsUseSharedReactions then require(parent.Reactions.ReactionTrigger) else nil

local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local useReactionEffects = ReactionEffectsContext.useReactionEffects

local v = { defaultReaction = reactionTruthTable.DEFAULT_REACTION }

local function decideWithSharedRules(reaction, kind: string, p)
	assert(applyReactionTrigger ~= nil and ReactionTrigger ~= nil, "expected the shared Reactions rules")
	local selectedReactions = {}
	if reaction ~= nil then
		selectedReactions[reaction] = true
	end
	local result = applyReactionTrigger(
		{ selectedReactions = selectedReactions, reactionCounts = {} },
		if kind == "tapButton" then ReactionTrigger.ButtonTap elseif kind == "doubleTap" then ReactionTrigger.DoubleTap else ReactionTrigger.PickerSelect,
		p,
		if FFlagMomentsFeedHeartReactions then v else nil
	)
	return {
		action = result.added ~= nil and "commit" or result.removed ~= nil and "clear" or "none",
		reaction = result.added,
		effectReaction = result.celebratedReaction,
	}
end

local function useReactionCommit()
	local moment = MomentContext.useMoment()
	local store = moment.store
	local reactionEffects = useReactionEffects()

	local feedOptional = useFeedOptional()

	local signalState = SignalsReact.useSignalState(GetMomentsCapabilities(false).getCanReactToMoments)

	return React.useCallback(function(p, vector2: Vector2?, p2)
		if not signalState then
			return
		end

		local selectedReaction = store.getSelectedReaction(false)

		local reaction
		if FFlagMomentsFeedHeartReactions then
			reaction = reactionTruthTable.normalizeDisplayReaction(selectedReaction)
		else
			reaction = selectedReaction
		end

		local v = if FFlagMomentsUseSharedReactions
			then decideWithSharedRules(reaction, p, p2)
			else reactionTruthTable.decide(reaction, p, p2)

		if v.action == "commit" and v.reaction ~= nil then
			store.commitReaction(v.reaction)
		elseif v.action == "clear" then
			store.clearReaction()
		end

		if feedOptional ~= nil and v.action ~= "none" then
			local data = store.getData(false)

			local feedItemId = data.feedItemId
			if feedItemId ~= nil and feedItemId ~= "" then
				local v2 = {
					itemId = feedItemId,
					tracingId = data.feedSessionId,
					contentType = data.contentType,
				}
				local success, result = pcall(function()
					if v.action == "commit" and v.reaction ~= nil then
						feedOptional.logAction(SignalActionType.AddReaction, v2, { reactionType = v.reaction })
					elseif v.action == "clear" then
						feedOptional.logAction(SignalActionType.RemoveReaction, v2, {})
					end
				end)
				if not success then
					warn("Failed to log reaction action event", result)
				end
			end
		end

		if reactionEffects ~= nil and v.effectReaction ~= nil then
			reactionEffects.spawnExplosion(v.effectReaction, vector2)
		end
	end, { store, reactionEffects, feedOptional, signalState })
end

return useReactionCommit