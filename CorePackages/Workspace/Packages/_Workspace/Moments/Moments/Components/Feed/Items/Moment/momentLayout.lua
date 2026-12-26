local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)

local function getInfoBottomGap(p, p2: number, p3: number)
	if p2 > 0 then
		return p.Padding.Medium
	end
	return math.max(p.Padding.XLarge, p3)
end

return {
	BOTTOM_UI_MAX_SIZE = Vector2.new(600, math.huge),
	AVATAR_SIZE = 30,

	USERNAME_SHIMMER = Vector2.new(160, 16),
	getInfoBottomGap = getInfoBottomGap,
}