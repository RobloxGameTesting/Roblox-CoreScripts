local Chrome = script:FindFirstAncestor("Chrome")
local parent = Chrome.Parent

local SharedFlags = require(parent.SharedFlags)

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagExperienceMenuGamepadExposureEnabled = SharedFlags.FFlagExperienceMenuGamepadExposureEnabled

game:DefineFastFlag("EnableInGameMenuChrome", false)
local defineFastFlag = game:DefineFastFlag("DebugEnableChromeOnUnsupportedDevices", false)

local VRService = game:GetService("VRService")
local tenFootInterface = require(parent.AppCommonLib).isTenFootInterface()
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled

return function()
	if defineFastFlag then
		return true
	end

	if VRService.VREnabled then
		if isInExperienceUIVREnabled then
			return true
		end

		return false
	end

	if FFlagExperienceMenuGamepadExposureEnabled then
		return true
	end

	if tenFootInterface and not FFlagEnableConsoleExpControls then
		return false
	end

	return game:GetFastFlag("EnableInGameMenuChrome")
end