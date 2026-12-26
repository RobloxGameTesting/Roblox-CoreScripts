local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)

local ReactionSize = MomentsCommon.Enums.ReactionSize

local Medium = ReactionSize.Medium

return {
	REACTED_REACTION_SIZE = Medium,
	EXPLOSION_LAYER_ZINDEX = 4,
	MAX_CONCURRENT_EXPLOSIONS = 3,
}