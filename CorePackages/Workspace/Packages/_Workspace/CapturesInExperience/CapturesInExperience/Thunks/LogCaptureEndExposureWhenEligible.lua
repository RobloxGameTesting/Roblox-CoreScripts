local Package = script.Parent.Parent

local canCreateMoments = require(Package.Utils.canCreateMoments)
local Constants = require(Package.Constants)
local isEligibleForMoments = require(Package.Utils.isEligibleForMoments)
local logCaptureEndLayerExposure = require(Package.Utils.logCaptureEndLayerExposure)
local WaitForMomentsEligibility = require(Package.Thunks.WaitForMomentsEligibility)

return function(p: number?)
	return function(object)
		if not canCreateMoments() then
			return
		end

		task.spawn(function()
			local result = object:dispatch(
				WaitForMomentsEligibility(game.GameId, Constants.MomentsEligibilityTimeout, p)
			)

			if result and isEligibleForMoments(object:getState()[Constants.RoduxKey].MomentsEligibility) then
				logCaptureEndLayerExposure()
			end
		end)
	end
end