local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)

local defineFastInt = game:DefineFastInt("MobileBreakpointInspectAndBuy", 850)

local function getViewType(vector: Vector2)
	local viewType = ViewType.Wide

	if vector.X > vector.Y and vector.X < defineFastInt then
		viewType = ViewType.WideLandscape
	elseif vector.X < defineFastInt then
		viewType = ViewType.Compact
	end

	return viewType
end

return getViewType