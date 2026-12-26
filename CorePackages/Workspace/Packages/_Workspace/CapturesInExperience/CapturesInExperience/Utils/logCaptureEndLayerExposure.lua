local parent = script.Parent.Parent
local parent2 = parent.Parent

local logMomentsLayerExposure = require(parent2.MomentsCommon).Utils.logMomentsLayerExposure

local function logCaptureEndLayerExposure()
	logMomentsLayerExposure("Moments.CaptureEnd")
end

return logCaptureEndLayerExposure