local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local RobloxAppEnums = require(parent.RobloxAppEnums)

local DeviceType = RobloxAppEnums.DeviceType

local dict = {
	[DeviceType.Desktop] = {
		startingOffsetPosition = 500,
		thumbnailHeight = 200,
		dualPanelBreakpoint = 1280,
		headerBarBackgroundHeight = 80,
		sideMargin = 48,
	},
	[DeviceType.Tablet] = {
		startingOffsetPosition = 200,
		thumbnailHeight = 150,
		dualPanelBreakpoint = math.huge,
		headerBarBackgroundHeight = 80,
		sideMargin = 48,
	},
	[DeviceType.Phone] = {
		startingOffsetPosition = 250,
		thumbnailHeight = 100,
		dualPanelBreakpoint = math.huge,
		headerBarBackgroundHeight = 24,
		sideMargin = 24,
	},
	[DeviceType.Console] = {
		startingOffsetPosition = 500,
		thumbnailHeight = 200,
		dualPanelBreakpoint = 1280,
		headerBarBackgroundHeight = 80,
		sideMargin = 48,
	},
	[DeviceType.VR] = {
		startingOffsetPosition = 500,
		thumbnailHeight = 200,
		dualPanelBreakpoint = 1280,
		headerBarBackgroundHeight = 80,
		sideMargin = 48,
	},
}

local function getPlatformConfig(key)
	local entry = dict[key]
	if entry == nil then
		return dict[DeviceType.Desktop]
	end
	return entry
end

return getPlatformConfig