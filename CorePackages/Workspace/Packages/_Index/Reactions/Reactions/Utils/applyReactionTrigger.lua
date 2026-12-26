local Reactions = script:FindFirstAncestor("Reactions")

local ReactionTrigger = require(Reactions.Enums.ReactionTrigger)
local ReactionType = require(Reactions.Enums.ReactionType)

local ThumbsUp = ReactionType.ThumbsUp
local defineFastFlag = game:DefineFastFlag("ReactionTriggerDefaultReaction", false)

local function getSoleReaction(selectedReactions) -- 1 equivalent call inferred from this helper
	for k, selectedReaction in selectedReactions do
		if selectedReaction then
			return k
		end
	end
	return nil
end

local function applyReactionTrigger(state, p, p2, p3)
	local allowMultiple = p3 ~= nil and p3.allowMultiple == true
	local v
	if defineFastFlag and p3 ~= nil and p3.defaultReaction ~= nil then
		v = p3.defaultReaction
	else
		v = ThumbsUp
	end

	local soleReaction = if allowMultiple then nil else getSoleReaction(state.selectedReactions) -- inferred equivalent call

	local v2
	if p == ReactionTrigger.PickerSelect then
		v2 = p2 or v
	elseif p == ReactionTrigger.ButtonTap then
		v2 = p2 or soleReaction or v
	else
		v2 = soleReaction or v
	end

	local flag = state.selectedReactions[v2] == true
	if flag and p == ReactionTrigger.DoubleTap then
		return { state = state, added = nil, removed = nil, celebratedReaction = v2 }
	end

	local clone = if allowMultiple then table.clone(state.selectedReactions) else {}
	local clone2 = table.clone(state.reactionCounts)
	local function decrement(key) -- 2 equivalent calls inferred from this helper
		local v = (clone2[key] or 0) - 1
		if v > 0 then
			clone2[key] = v
		else
			clone2[key] = nil
		end
	end

	if flag then
		clone[v2] = nil
		decrement(v2) -- inferred equivalent call
		return {
			state = { selectedReactions = clone, reactionCounts = clone2 },
			added = nil,
			removed = v2,
			celebratedReaction = nil,
		}
	end

	if soleReaction ~= nil then
		decrement(soleReaction) -- inferred equivalent call
	end
	clone[v2] = true
	clone2[v2] = (clone2[v2] or 0) + 1

	return {
		state = { selectedReactions = clone, reactionCounts = clone2 },
		added = v2,
		removed = soleReaction,
		celebratedReaction = v2,
	}
end

return applyReactionTrigger