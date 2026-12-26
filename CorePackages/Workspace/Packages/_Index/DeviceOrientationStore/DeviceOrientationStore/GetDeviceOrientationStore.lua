local DeviceOrientationStore = script:FindFirstAncestor("DeviceOrientationStore")
local parent = DeviceOrientationStore.Parent

local Signals = require(parent.Signals)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild

return Signals.createComputed(function()
	local signal, setDeviceOrientation = Signals.createSignal(nil)

	local computed = Signals.createComputed(function(p)
		return signal(p) == DeviceOrientationMode.Portrait
	end)

	local computed2 = Signals.createComputed(function(p)
		return IsVRAppBuild() or computed(p)
	end)

	local function reset()
		setDeviceOrientation(nil)
	end

	return {
		getDeviceOrientation = signal,
		getIsPortrait = computed,
		getIsAvatarScenePortrait = computed2,
		setDeviceOrientation = setDeviceOrientation,
		reset = reset,
	}
end)