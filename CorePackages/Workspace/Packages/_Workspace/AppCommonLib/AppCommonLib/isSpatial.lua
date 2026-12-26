local AppCommonLib = script:FindFirstAncestor("AppCommonLib")
local parent = AppCommonLib.Parent

local VRService = require(parent.MockableProxyServices).VRService
local isVRModeInStudio = require(script.Parent.isVRModeInStudio)

local function isSpatial()
	if isVRModeInStudio() then
		return true
	end

	return VRService.VREnabled
end

return isSpatial