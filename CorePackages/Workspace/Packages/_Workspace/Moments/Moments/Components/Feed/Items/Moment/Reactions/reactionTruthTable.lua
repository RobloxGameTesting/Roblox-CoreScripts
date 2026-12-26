local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local FFlagMomentsFeedHeartReactions = require(Moments.Flags.FFlagMomentsFeedHeartReactions)

local ReactionType = MomentsCommon.Enums.ReactionType

local v = if FFlagMomentsFeedHeartReactions then ReactionType.Heart else ReactionType.ThumbsUp

local function decide(effectReaction, kind: string, p)
	local flag = effectReaction ~= nil

	if kind == "tapButton" then
		if flag then
			return { action = "clear", reaction = nil, effectReaction = nil }
		end
		return { action = "commit", reaction = v, effectReaction = v }
	elseif kind == "doubleTap" then
		if flag then
			return { action = "none", reaction = nil, effectReaction = effectReaction }
		end
		return { action = "commit", reaction = v, effectReaction = v }
	end

	local v2 = p or v
	if flag and v2 == effectReaction then
		return { action = "clear", reaction = nil, effectReaction = nil }
	end

	return { action = "commit", reaction = v2, effectReaction = v2 }
end

local function normalizeDisplayReaction(reaction) -- 1 equivalent call inferred from this helper
	if reaction == ReactionType.ThumbsUp then
		return ReactionType.Heart
	end
	return reaction
end

local function foldDisplayReactionCounts(items)
	local count = 0
	local result = {}
	for _, item in items do
		if normalizeDisplayReaction(item.reaction) == ReactionType.Heart then -- inferred equivalent call
			count += item.count
		else
			table.insert(result, item)
		end
	end
	if count > 0 then
		table.insert(result, {
			reaction = ReactionType.Heart,
			count = count,
		})
	end
	table.sort(result, function(a, b): boolean
		if a.count ~= b.count then
			return a.count > b.count
		end
		return a.reaction < b.reaction
	end)
	return result
end

return {
	DEFAULT_REACTION = v,
	decide = decide,
	foldDisplayReactionCounts = foldDisplayReactionCounts,
	normalizeDisplayReaction = normalizeDisplayReaction,
}