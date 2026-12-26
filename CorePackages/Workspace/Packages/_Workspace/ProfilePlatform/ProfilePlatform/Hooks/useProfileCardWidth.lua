local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local InputUi = require(parent.InputUi)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactUtils = require(parent.RoactUtils)
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getSafeAreaSize = InputUi.getSafeAreaSize
local useNavBarSize = require(parent.AppNavBar).useNavBarSize
local Constants = require(ProfilePlatform.Common.Constants)

return function(flag: boolean): number
	local screenSize = useScreenSize()
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local safeAreaSize = getSafeAreaSize(screenSize, result)
	local navBarSize = useNavBarSize()

	if flag then
		return math.max(Constants.MINIMUN_CONTAINER_WIDTH, math.floor((safeAreaSize.X.Offset - navBarSize) / 3))
	end
	return math.min(safeAreaSize.X.Offset, Constants.MAXIMUM_CONTAINER_WIDTH)
end