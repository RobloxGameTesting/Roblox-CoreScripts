local AppChat = script:FindFirstAncestor("AppChat")

local RoundedVariant = require(AppChat.Enums.RoundedVariant)
local getCornerRadii = require(script.Parent.Parent.getCornerRadii)

local dict = {
	[RoundedVariant.Top] = { topLeft = true, topRight = true },
	[RoundedVariant.TopLeft] = { topLeft = true },
	[RoundedVariant.TopRight] = { topRight = true },
}
local function getGameCardThumbnailCornerRadii(p, p2: number)
	local v = dict[p or RoundedVariant.Top] or dict[RoundedVariant.Top]
	return getCornerRadii(v, p2)
end

return getGameCardThumbnailCornerRadii