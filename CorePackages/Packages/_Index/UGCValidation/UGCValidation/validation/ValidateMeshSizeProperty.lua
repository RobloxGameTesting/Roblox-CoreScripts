local Package = script.Parent.Parent
local Constants = require(Package.Constants)

local Analytics = require(Package.Analytics)

local util = Package.util
local floatEquals = require(Package.util.floatEquals)
local Types = require(util.Types)
local pcallDeferred = require(util.pcallDeferred)
local getMeshSize = require(util.getMeshSize)
local getEditableMeshFromContext = require(util.getEditableMeshFromContext)
local FailureReasonsAccumulator = require(util.FailureReasonsAccumulator)

local ValidateMeshSizeProperty = {}

local function reportFailure(message: string, p: string, p2, flag: boolean)
	if flag and p2.isServer ~= nil and p2.isServer then
		error(message)
	end

	Analytics.reportFailure(p, nil, p2)
	return false, { message }
end

local function vector3Equals(meshSize: Vector3, p: Vector3) -- 1 equivalent call inferred from this helper
	return floatEquals(meshSize.X, p.X, 0.00001)
		and floatEquals(meshSize.Y, p.Y, 0.00001)
		and floatEquals(meshSize.Z, p.Z, 0.00001)
end

local function calculateMeshSize(instance, p)
	local state = {
		fullName = instance:GetFullName(),
		fieldName = "MeshId",
		contentId = instance.MeshId,
		context = instance.Name,
	}

	local editableMesh, editableMesh2 = getEditableMeshFromContext(instance, "MeshId", p)
	if not editableMesh then
		return reportFailure(
			string.format("Mesh for '%s' failed to load. Make sure the mesh exists and try again.", instance.Name),
			Analytics.ErrorType.validateMeshSizeProperty_FailedToLoadMesh,
			p,
			false
		)
	end

	state.editableMesh = editableMesh2

	local success, result = pcallDeferred(function()
		return getMeshSize(state)
	end, p)

	if not success then
		return reportFailure(
			string.format("Mesh for '%s' failed to load. Make sure the mesh exists and try again.", instance.Name),
			Analytics.ErrorType.validateMeshSizeProperty_FailedToLoadMesh,
			p,
			true
		)
	end
	return true, nil, result
end

local function validateInternal(instance, p)
	local now = tick()

	local meshSize, v, v2 = calculateMeshSize(instance, p)
	if not meshSize or not v2 then
		return meshSize, v
	end

	if not vector3Equals(instance.MeshSize, v2) then -- inferred equivalent call
		return reportFailure(
			string.format("Calculated mesh size for %s does not match MeshSize property value", instance.Name),
			Analytics.ErrorType.validateMeshSizeProperty_Mismatch,
			p,
			false
		)
	end

	Analytics.recordScriptTime(script.Name, now, p)
	return true
end

function ValidateMeshSizeProperty.validateSingleMeshPart(instance, p)
	if p.allowEditableInstances then
		return true
	end
	return validateInternal(instance, p)
end

function ValidateMeshSizeProperty.validateBodyAsset(instance, p)
	local now = tick()

	if p.allowEditableInstances then
		return true
	end

	local assetTypeEnum = p.assetTypeEnum

	if Enum.AssetType.DynamicHead == assetTypeEnum then
		local v, v2 = validateInternal(instance, p)
		Analytics.recordScriptTime(script.Name, now, p)
		return v, v2
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	local entry = Constants.ASSET_TYPE_INFO[assetTypeEnum]
	for childName in entry.subParts do
		local child = instance:FindFirstChild(childName)
		assert(child)

		failureReasonsAccumulator:updateReasons(validateInternal(child, p))
	end

	Analytics.recordScriptTime(script.Name, now, p)
	return failureReasonsAccumulator:getFinalResults()
end

return ValidateMeshSizeProperty