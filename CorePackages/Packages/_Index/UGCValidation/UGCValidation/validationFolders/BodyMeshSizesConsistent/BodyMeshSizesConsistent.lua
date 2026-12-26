local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getMeshMinMax = require(Package.util.getMeshMinMax)
local getMeshSize = require(Package.util.getMeshSize)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)
local getExpectedPartSize = require(Package.util.getExpectedPartSize)
local getMeshInfo = require(Package.util.getMeshInfo)

local BodyMeshSizesConsistent = {}

BodyMeshSizesConsistent.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
BodyMeshSizesConsistent.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
	ValidationEnums.SharedDataMember.consumerConfig,
}
BodyMeshSizesConsistent.conditionalData = {
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.outerCagesData,
}
BodyMeshSizesConsistent.expectedFailures = {}

local function calculateMeshSizeForPart(instance, p)
	local state = {
		fullName = instance:GetFullName(),
		fieldName = "MeshId",
		contentId = instance.MeshId,
		context = instance.Name,
	}

	local editableMesh, editableMesh2 = getEditableMeshFromContext(instance, "MeshId", p)
	if not editableMesh then
		return false, nil
	end

	state.editableMesh = editableMesh2

	local meshSize = getMeshSize(state)
	return true, meshSize
end

local function validateWrapTargetComparison(scale: Vector3, instance, p, call)
	local meshInfo, _, v = getMeshInfo(instance, Constants.MESH_CONTENT_TYPE.RENDER_MESH, p)
	if not meshInfo then
		call:fail(ErrorSourceStrings.Keys.BodyMesh_LoadFailed, { meshName = instance:GetFullName() }, instance)
		return
	end

	local wrapTarget = instance:FindFirstChildWhichIsA("WrapTarget")
	if not wrapTarget then
		return
	end

	local meshInfo2, _, v2 = getMeshInfo(wrapTarget, Constants.MESH_CONTENT_TYPE.OUTER_CAGE, p)
	if not meshInfo2 then
		call:fail(ErrorSourceStrings.Keys.BodyMesh_LoadFailed, { meshName = wrapTarget:GetFullName() }, instance)
		return
	end

	v.scale = scale
	v2.scale = scale

	local renderVsWrapMeshMaxDiff = Constants.RenderVsWrapMeshMaxDiff

	local meshMinMax, _, v3, v4 = getMeshMinMax(v, p)
	if not meshMinMax then
		call:fetchError("Failed to read mesh: " .. v.fullName)
		return
	end

	local meshMinMax2, _, v5, v6 = getMeshMinMax(v2, p)
	if not meshMinMax2 then
		call:fetchError("Failed to read mesh: " .. v2.fullName)
		return
	end

	if (v3 - v5).Magnitude > renderVsWrapMeshMaxDiff or (v4 - v6).Magnitude > renderVsWrapMeshMaxDiff then
		local meshContext = v.fullName .. "." .. v.fieldName
		local otherMeshContext = v2.fullName .. "." .. v2.fieldName
		call:fail(ErrorSourceStrings.Keys.BodyMesh_SizeMismatch, {
			meshContext = meshContext,
			maxDiff = string.format("%.2f", renderVsWrapMeshMaxDiff),
			otherMeshContext = otherMeshContext,
		}, instance)
	end
end

function BodyMeshSizesConsistent.run(call, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType
	local validationEnv = data.consumerConfig.validationEnv
	local isBackend = validationEnv == ValidationEnums.ValidationEnv.Backend

	local editableMeshes = {}
	if data.renderMeshesData then
		local descendants = rootInstance:GetDescendants()
		table.insert(descendants, rootInstance)
		for _, descendant in descendants do
			local entry = data.renderMeshesData[descendant.Name]
			if entry and entry.editable then
				editableMeshes[descendant] = {
					MeshId = { instance = entry.editable, created = entry.createdInValidation },
				}
			end
		end
	end
	if data.outerCagesData then
		local descendants = rootInstance:GetDescendants()
		table.insert(descendants, rootInstance)

		for _, baseWrap in descendants do
			if baseWrap:IsA("BaseWrap") and baseWrap.Parent then
				local entry = data.outerCagesData[baseWrap.Parent.Name]
				if entry and entry.editable then
					editableMeshes[baseWrap] = {
						CageMeshId = { instance = entry.editable, created = entry.createdInValidation },
					}
				end
			end
		end
	end

	local v = {
		assetTypeEnum = assetType,
		isServer = isBackend,
		editableMeshes = editableMeshes,
		bypassFlags = { skipPhysicsDataReset = true },
	}
	local function validateSingleMeshPart(instance)
		local meshSizeForPart, meshSize = calculateMeshSizeForPart(instance, v)
		if not meshSizeForPart or not meshSize then
			call:fail(ErrorSourceStrings.Keys.BodyMesh_LoadFailed, {
				meshName = instance:GetFullName(),
			}, instance)
			return
		end

		local scale = getExpectedPartSize(instance, v) / meshSize

		validateWrapTargetComparison(scale, instance, v, call)
	end

	local entry = Constants.ASSET_TYPE_INFO[assetType]
	if Enum.AssetType.DynamicHead == assetType then
		validateSingleMeshPart(rootInstance)
	else
		if not entry then
			return
		end
		for childName in pairs(entry.subParts) do
			local child = rootInstance:FindFirstChild(childName)
			if child then
				validateSingleMeshPart(child)
			end
		end
	end
end

return BodyMeshSizesConsistent