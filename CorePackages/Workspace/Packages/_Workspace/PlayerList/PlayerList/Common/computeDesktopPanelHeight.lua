local parent = script.Parent.Parent
local Constants = require(parent.Common.Constants)

local function computeDesktopPanelHeight(p: number, p2: number, p3: number): number
	local product = p * Constants.DESKTOP_MAX_VIEWPORT_FRACTION
	return math.max(math.min(p2, product), p3)
end

return computeDesktopPanelHeight