local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AppNavBar = require(parent.AppNavBar)
local AppSystemBar = require(parent.AppSystemBar)
local FFlagMomentsFeedAboveNavBar = require(Moments.Flags.FFlagMomentsFeedAboveNavBar)

local useNavBarSize = AppNavBar.useNavBarSize
local useNavBarPlacement = AppNavBar.useNavBarPlacement
local Placement = AppNavBar.Placement

local function useScreenBottomInset()
	local navBarPlacement = useNavBarPlacement()
	local navBarSize = useNavBarSize()
	local size = if FFlagMomentsFeedAboveNavBar then AppSystemBar.Constants.BOTTOM_BAR_SIZE else navBarSize
	return if navBarPlacement == Placement.Bottom then size else 0
end

return useScreenBottomInset