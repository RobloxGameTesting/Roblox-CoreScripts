local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)

local Types = require(Package.util.Types)
local pcallDeferred = require(Package.util.pcallDeferred)
local getFIntUGCLCCagingRelevancyMinimum = require(Package.flags.getFIntUGCLCCagingRelevancyMinimum)

local function validateLCCagingRelevancy(p, p2, p3, vector3: Vector3, vector3_2: Vector3, p4)
	local success, v, v2 = pcallDeferred(function()
		return UGCValidationService:GetEditableCagingRelevancyMetrics(
			p.editableMesh,
			p2.editableMesh,
			p3.editableMesh,
			vector3,
			vector3_2
		)
	end, p4)

	if not success then
		Analytics.reportFailure(Analytics.ErrorType.validateCagingRelevancy_FailedToExecute, nil, p4)

		return false, { string.format(
				"Failed to execute cage relevancy detection for '%s'. Make sure the cage mesh exists and try again.",
				p3.fullName
			) }
	end

	if v2 == 0 then
		return true
	end

	local rounded = math.floor(100 * v / v2)

	if getFIntUGCLCCagingRelevancyMinimum() > rounded then
		Analytics.reportFailure(Analytics.ErrorType.validateCagingRelevancy_IrrelevantCaging, nil, p4)

		return false, {
			string.format(
				"Validation detected %d%% of the outer cage edits do not cover the accessory. Make sure you are moving the outer cage only where needed."
					.. "[Read more](https://create.roblox.com/docs/art/validation-errors#cageRelevancy)",
				100 - rounded
			),
		}
	end
	return true
end

return validateLCCagingRelevancy