local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Display = require(parent.Display)

local Constants = require(InExperienceSideSheet.Common.Constants)
local FFlagKeepSideSheetOpenBesideMenu = require(InExperienceSideSheet.Flags).FFlagKeepSideSheetOpenBesideMenu

return function(p: number, p2: number, p3: number)
	local v = Constants.MenuScreenMargin * 2
	if FFlagKeepSideSheetOpenBesideMenu then
		local deviceSafePadding = Display.GetDisplayStore(false).getDeviceSafePadding(false)
		local clamped = math.max(0, Constants.MenuScreenMargin - deviceSafePadding.left)
		v = clamped + math.max(0, Constants.MenuScreenMargin - deviceSafePadding.right)
	end
	return p - p2 - v - p3
end