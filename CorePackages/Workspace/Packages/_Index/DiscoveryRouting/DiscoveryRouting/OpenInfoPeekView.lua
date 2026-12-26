local DiscoveryRouting = script:FindFirstAncestor("DiscoveryRouting")
local parent = DiscoveryRouting.Parent
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local DeviceType = RobloxAppEnums.DeviceType
local getDeviceType = require(parent.AppCommonLib).getDeviceType
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FFlagUseSignalsForDeviceOrientation = SharedFlags.FFlagUseSignalsForDeviceOrientation

local getDeviceOrientationStore = if FFlagUseSignalsForDeviceOrientation
	then require(parent.DeviceOrientationStore).GetDeviceOrientationStore
	else nil

return function(title: string, body: string)
	return function(object)
		local deviceOrientation
		if FFlagUseSignalsForDeviceOrientation then
			deviceOrientation = getDeviceOrientationStore(false).getDeviceOrientation(false)
		else
			deviceOrientation = object:getState().DeviceOrientation
		end
		local deviceType = getDeviceType(deviceOrientation)
		if deviceType ~= DeviceType.Phone and deviceType ~= DeviceType.Tablet then
			return
		end

		local v = {
			name = AppPage.InfoPeekView,
			extraProps = {
				title = title,
				body = body,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			object:dispatch(navigateDown(v))
		end
	end
end