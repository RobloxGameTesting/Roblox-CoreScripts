local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)

local getFIntUGCValidateRenderMeshInsideOuterCageMeshThreshold = require(Package.flags.getFIntUGCValidateRenderMeshInsideOuterCageMeshThreshold)

local Types = require(Package.util.Types)
local pcallDeferred = require(Package.util.pcallDeferred)

local function validateRenderMeshInsideOuterCageMesh(p, p2, p3, p4)
	local now = tick()

	local success, v = pcallDeferred(function()
		return UGCValidationService:CalculateEditableMeshInsideMeshPercentage(
			p2.editableMesh,
			p3.editableMesh,
			p.CageOrigin:Inverse(),
			Vector3.one
		)
	end, p4)

	if not success then
		local message = string.format(
			"Failed to execute render mesh inside outer mesh check for '%s' and '%s'. Make sure the meshes exists and try again.",
			p2.fullName,
			p3.fullName
		)
		if p4.isServer then
			error(message)
		end

		Analytics.reportFailure(
			Analytics.ErrorType.validateRenderMeshInsideOuterCageMesh_FailedToExecute,
			nil,
			p4
		)
		return false, { message }
	end

	v *= 100
	if v < getFIntUGCValidateRenderMeshInsideOuterCageMeshThreshold() then
		Analytics.reportFailure(
			Analytics.ErrorType.validateRenderMeshInsideOuterCageMesh_MaxOutsideCageMeshExceeded,
			nil,
			p4
		)

		local text = string.format(
			"Validation detected %d%% of the accessory is outside its outer cage. Make adjustments to have more of the accessory placed between the cages",
			100 - math.floor(v)
		)
		text ..= "[Read more](https://create.roblox.com/docs/art/validation-errors#cageInsideMesh)"

		return false, { text }
	end

	Analytics.recordScriptTime(script.Name, now, p4)
	return true
end

return validateRenderMeshInsideOuterCageMesh