local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)

local v = game:DefineFastInt("UGCValidateFacialBoundsScale", 120) / 100
local getExpectedPartSize = require(Package.util.getExpectedPartSize)
local Types = require(Package.util.Types)
local pcallDeferred = require(Package.util.pcallDeferred)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local getEngineFeatureEngineUGCValidateMinMaxMeshSizeAcrossAllFacs = require(Package.flags.getEngineFeatureEngineUGCValidateMinMaxMeshSizeAcrossAllFacs)

local function validateFacialBounds(instance, p)
	local isServer = p.isServer

	local success, result = pcallDeferred(function()
		local expectedPartSize = getExpectedPartSize(instance, p)

		local editableMesh, v2 = getEditableMeshFromContext(instance, "MeshId", p)
		if not editableMesh then
			error("Failed to retrieve MeshContent")
		end
		return UGCValidationService:ValidateEditableMeshFacialBounds(
			v2,
			v,
			expectedPartSize
		)
	end, p)

	if not success then
		local message = string.format(
			"Failed to load mesh data for '%s'. Make sure the mesh exists and try again.",
			instance:GetFullName()
		)
		if isServer ~= nil and isServer then
			error(message)
		end
		return false, { message }
	elseif not result then
		return false, { string.format(
				"DynamicHead (%s) when emoting surpasses the expected bounding box",
				instance:GetFullName()
			) }
	end

	return true
end

local function validateDynamicHeadData(instance, p)
	local now = tick()

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	if not getEngineFeatureEngineUGCValidateMinMaxMeshSizeAcrossAllFacs() then
		failureReasonsAccumulator:updateReasons(validateFacialBounds(instance, p))
	end

	Analytics.recordScriptTime(script.Name, now, p)
	return failureReasonsAccumulator:getFinalResults()
end

return validateDynamicHeadData