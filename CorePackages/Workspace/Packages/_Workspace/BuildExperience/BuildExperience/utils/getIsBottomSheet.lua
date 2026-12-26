local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Display = require(parent.Display)
local Signals = require(parent.Signals)

local function getIsBottomSheet(p): boolean
	local displayStore = Display.GetDisplayStore(p)
	local viewportSize = displayStore.getViewportSize(p)
	return displayStore.getDisplaySize(p) == Enum.DisplaySize.Small and viewportSize.X <= viewportSize.Y
end

return getIsBottomSheet