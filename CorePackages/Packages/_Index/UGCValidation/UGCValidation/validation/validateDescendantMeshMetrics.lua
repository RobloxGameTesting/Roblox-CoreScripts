local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local validateSkinningTransfer = require(Package.validation.validateSkinningTransfer)

local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local ParseContentIds = require(Package.util.ParseContentIds)
local getMeshMinMax = require(Package.util.getMeshMinMax)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning = require(Package.flags.getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning)

local function validateIsSkinned(instance, isServer: boolean?, allowEditableInstances: boolean?, data)
	local attribute = instance:GetAttribute(Constants.AlternateMeshIdAttributeName)
	if not instance.HasSkinnedMesh and (attribute == nil or attribute == "" or not allowEditableInstances) then
		Analytics.reportFailure(
			Analytics.ErrorType.validateDescendantMeshMetrics_NoSkinningInfo,
			nil,
			data
		)
		return false, { `Missing skinning data for {instance.Name}.MeshId. You need to skin your model.` }
	end

	local success, result = pcall(function()
		local editableMesh, v = getEditableMeshFromContext(instance, "MeshId", data)
		if not editableMesh then
			error("Failed to retrieve MeshContent")
		end
		return UGCValidationService:ValidateSkinnedEditableMesh(v)
	end)

	if not success then
		if isServer then
			error("Failed to retrieve mesh data to validate skinned mesh")
		end

		Analytics.reportFailure(
			Analytics.ErrorType.validateDescendantMeshMetrics_FailedToLoadMesh,
			nil,
			data
		)
		return false, { "Failed to retrieve mesh data to validate skinned mesh" }
	end

	if not result then
		local message = `Detected mismatch between model and skinned data for {instance.Name}. You need to re-skin your model to fix this issue.`
		if isServer then
			error(message)
		end
		Analytics.reportFailure(
			Analytics.ErrorType.validateDescendantMeshMetrics_HasSkinnedMeshMismatch,
			nil,
			data
		)
		return false, { message }
	end
	return true
end

local function validateMeshIsAtOrigin(state, vector3: Vector3?, vector3_2: Vector3?, data)
	local v = (vector3_2 - vector3) / 2
	if (vector3 + v).Magnitude > 0.001 then
		Analytics.reportFailure(
			Analytics.ErrorType.validateDescendantMeshMetrics_TooFarFromOrigin,
			nil,
			data
		)

		return false, { string.format(
				"Bounds for the mesh '%s' are not centered at the origin. The max allowed distance is '%f'",
				state.fullName,
				0.001
			) }
	end
	return true
end

local function validateDescendantMeshMetrics(p, data)
	local isServer = data.isServer

	assert(data.assetTypeEnum ~= nil, "assetTypeEnum required in validationContext for validateDescendantMeshMetrics")

	local allowEditableInstances = data.allowEditableInstances

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	local parsed = ParseContentIds.parse(p, Constants.MESH_CONTENT_ID_FIELDS, data)

	for _, v in parsed do
		local state = {
			fullName = v.instance:GetFullName(),
			fieldName = v.fieldName,
			contentId = v.instance[v.fieldName],
			context = v.instance.Name,
		}

		local editableMesh, editableMesh2 = getEditableMeshFromContext(v.instance, v.fieldName, data)
		if not editableMesh then
			return false, { string.format(
					"Failed to load mesh for '%s'. Make sure mesh exists and try again.",
					v.instance.Name
				) }
		end

		state.editableMesh = editableMesh2

		if v.instance.ClassName == "MeshPart" then
			assert(v.fieldName == "MeshId")

			local meshMinMax, v2, v3, v4 = getMeshMinMax(state, data)
			if not meshMinMax then
				failureReasonsAccumulator:updateReasons(false, v2)
			end

			if meshMinMax then
				local now = tick()
				failureReasonsAccumulator:updateReasons(validateMeshIsAtOrigin(state, v3, v4, data))
				Analytics.recordScriptTime("validateMeshIsAtOrigin", now, data)
			end

			local now = tick()
			failureReasonsAccumulator:updateReasons(
				validateIsSkinned(v.instance, isServer, allowEditableInstances, data)
			)
			Analytics.recordScriptTime("validateIsSkinned", now, data)

			if not getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning() then
				failureReasonsAccumulator:updateReasons(validateSkinningTransfer(v.instance, data))
			end
		elseif v.instance.ClassName == "WrapTarget" then
			assert(v.fieldName == "CageMeshId")
			state.fullName ..= "OuterCage"
		end
	end

	return failureReasonsAccumulator:getFinalResults()
end

return validateDescendantMeshMetrics