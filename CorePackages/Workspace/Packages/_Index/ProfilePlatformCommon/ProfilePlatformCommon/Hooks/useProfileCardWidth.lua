local ProfilePlatformCommon = script:FindFirstAncestor("ProfilePlatformCommon")
local parent = ProfilePlatformCommon.Parent

local InputUi = require(parent.InputUi)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactUtils = require(parent.RoactUtils)
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getSafeAreaSize = InputUi.getSafeAreaSize
local useNavBarSize = require(parent.AppNavBar).useNavBarSize
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader

return function(): number
	local screenSize = useScreenSize()
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local safeAreaSize = getSafeAreaSize(screenSize, result)

	local flag = safeAreaSize.X.Offset > safeAreaSize.Y.Offset

	local navBarSize = useNavBarSize()

	if FFlagProfilePlatformNewProfileHeader then
		if flag then
			return math.max(456, math.floor((safeAreaSize.X.Offset - navBarSize) / 3))
		end
		return math.min(safeAreaSize.X.Offset, 640)
	end
	return math.min(safeAreaSize.X.Offset, 640)
end