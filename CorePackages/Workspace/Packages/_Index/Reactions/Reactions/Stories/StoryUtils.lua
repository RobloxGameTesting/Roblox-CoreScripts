local Reactions = script:FindFirstAncestor("Reactions")

local Constants = require(Reactions.Constants)
local ReactionType = require(Reactions.Enums.ReactionType)
local applyReactionTrigger = require(Reactions.Utils.applyReactionTrigger)

local function describeSelection(dict): string
	local possibleReactions = {}
	for _, possibleReaction in Constants.PossibleReactions do
		if dict[possibleReaction] then
			table.insert(possibleReactions, possibleReaction)
		end
	end
	return if #possibleReactions > 0 then table.concat(possibleReactions, ", ") else "none"
end

local function describeChange(p): string
	local texts = {}
	if p.added then
		table.insert(texts, `added {p.added}`)
	end
	if p.removed then
		table.insert(texts, `removed {p.removed}`)
	end
	return if #texts > 0 then table.concat(texts, ", ") else "none"
end

return {
	describeSelection = describeSelection,
	describeChange = describeChange,
}