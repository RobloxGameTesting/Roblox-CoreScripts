local MomentScenes = script:FindFirstAncestor("MomentScenes")
local parent = MomentScenes.Parent
local SafeFlags = require(parent.SafeFlags)

local function getEngineFeature(p: string) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return game:GetEngineFeature(p)
	end)
	return success and result == true
end

return {
	MomentScenesSnapshot3D = SafeFlags.createGetFFlag("MomentScenesSnapshot3D")(),

	CaptureServiceGetScreenshotCaptureObject = getEngineFeature("CaptureServiceGetScreenshotCaptureObject"), -- inferred equivalent call

	CaptureServiceScene3DSnapshot = getEngineFeature("CaptureServiceScene3DSnapshot"), -- inferred equivalent call
}