local Reactions = script:FindFirstAncestor("Reactions")

local Constants = require(Reactions.Constants)
local ReactionType = require(Reactions.Enums.ReactionType)

local function getTopReactions(byReactionType, p: number)
	local list = {}
	local totalCount = 0

	for displayOrder, reactionType in Constants.PossibleReactions do
		local count = byReactionType[reactionType] or 0
		if count > 0 then
			table.insert(list, {
				reactionType = reactionType,
				count = count,
				displayOrder = displayOrder,
			})
			totalCount += count
		end
	end

	table.sort(list, function(a, b): boolean
		if a.count ~= b.count then
			return a.count > b.count
		end
		return a.displayOrder < b.displayOrder
	end)

	local reactions = {}
	for i = 1, math.min(p, #list) do
		reactions[i] = list[i].reactionType
	end

	return {
		reactions = reactions,
		totalCount = totalCount,
	}
end

return getTopReactions