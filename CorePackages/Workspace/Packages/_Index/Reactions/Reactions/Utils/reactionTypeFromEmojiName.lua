local Reactions = script:FindFirstAncestor("Reactions")

local Constants = require(Reactions.Constants)
local ReactionType = require(Reactions.Enums.ReactionType)

local possibleReactions = { crying = ReactionType.Cry }
for _, possibleReaction in Constants.PossibleReactions do
	possibleReactions[possibleReaction] = possibleReaction
end

local function reactionTypeFromEmojiName(text: string)
	return possibleReactions[string.gsub(string.lower(text), "%-", "")]
end

return reactionTypeFromEmojiName