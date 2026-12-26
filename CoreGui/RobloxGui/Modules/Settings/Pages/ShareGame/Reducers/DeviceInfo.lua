local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable
local Constants = require(ShareGame.Constants)

local SetDeviceLayout = require(ShareGame.Actions.SetDeviceLayout)
local setDeviceOrientation = require(CorePackages.Workspace.Packages.DeviceOrientationRodux).Actions.SetDeviceOrientation
local SetIsSmallTouchScreen = require(ShareGame.Actions.SetIsSmallTouchScreen)

return function(p, data)
	p = p or {
		DeviceLayout = Constants.DeviceLayout.DESKTOP,
		DeviceOrientation = Constants.DeviceOrientation.INVALID,
		IsSmallTouchScreen = false,
	}

	if data.type == setDeviceOrientation.name then
		p = Immutable.Set(p, "DeviceOrientation", data.deviceOrientation)
	elseif data.type == SetDeviceLayout.name then
		p = Immutable.Set(p, "DeviceLayout", data.deviceLayout)
	elseif data.type == SetIsSmallTouchScreen.name then
		p = Immutable.Set(p, "IsSmallTouchScreen", data.isSmallTouchScreen)
	end

	return p
end