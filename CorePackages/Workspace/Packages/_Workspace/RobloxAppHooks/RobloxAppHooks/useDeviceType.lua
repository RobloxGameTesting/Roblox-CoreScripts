local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState

local RobloxAppEnums = require(parent.RobloxAppEnums)
local getDeviceType = require(parent.AppCommonLib).getDeviceType

local FFlagUseSignalsForDeviceOrientation = require(parent.SharedFlags).FFlagUseSignalsForDeviceOrientation

local getDeviceOrientationStore = if FFlagUseSignalsForDeviceOrientation
	then require(parent.DeviceOrientationStore).GetDeviceOrientationStore
	else nil

local function useDeviceType()
	local v = if FFlagUseSignalsForDeviceOrientation
		then useSignalState(getDeviceOrientationStore(false).getDeviceOrientation)
		else useSelector(function(p)
			return p.DeviceOrientation
		end)

	return getDeviceType(v)
end

return useDeviceType