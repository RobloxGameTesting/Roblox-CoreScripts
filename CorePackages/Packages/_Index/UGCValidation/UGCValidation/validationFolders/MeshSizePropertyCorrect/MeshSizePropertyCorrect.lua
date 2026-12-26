local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local floatEquals = require(Package.util.floatEquals)
local getMeshSize = require(Package.util.getMeshSize)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local MeshSizePropertyCorrect = {}

MeshSizePropertyCorrect.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeshSizePropertyCorrect.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
	ValidationEnums.SharedDataMember.consumerConfig,
}
MeshSizePropertyCorrect.conditionalData = { ValidationEnums.SharedDataMember.renderMeshesData }
MeshSizePropertyCorrect.expectedFailures = {}

local function vector3Equals(meshSize: Vector3, meshSize2: Vector3) -- 1 equivalent call inferred from this helper
	return floatEquals(meshSize.X, meshSize2.X, 0.00001)
		and floatEquals(meshSize.Y, meshSize2.Y, 0.00001)
		and floatEquals(meshSize.Z, meshSize2.Z, 0.00001)
end

local function validateSingleMeshPart(instance, p, call)
	local state = {
		fullName = instance:GetFullName(),
		fieldName = "MeshId",
		contentId = instance.MeshId,
		context = instance.Name,
	}

	local editableMesh, editableMesh2 = getEditableMeshFromContext(instance, "MeshId", p)
	if not editableMesh then
		call:fail(ErrorSourceStrings.Keys.MeshSize_LoadFailed, { meshName = instance.Name }, instance)
		return
	end

	state.editableMesh = editableMesh2

	local meshSize = getMeshSize(state)

	if not vector3Equals(instance.MeshSize, meshSize) then -- inferred equivalent call
		call:fail(ErrorSourceStrings.Keys.MeshSize_Mismatch, { meshName = instance.Name }, instance)
	end
end

function MeshSizePropertyCorrect.run(object, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType

	local isBackend = data.consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend

	if data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC then
		return
	end

	local editableMeshes = {}
	if data.renderMeshesData then
		local descendants = rootInstance:GetDescendants()
		table.insert(descendants, rootInstance)
		for _, descendant in descendants do
			local entry = data.renderMeshesData[descendant.Name]
			if entry and entry.editable then
				editableMeshes[descendant] = { MeshId = { instance = entry.editable, created = false } }
			end
		end
	end

	local v = {
		assetTypeEnum = assetType,
		isServer = isBackend,
		editableMeshes = editableMeshes,
	}

	if Enum.AssetType.DynamicHead == assetType then
		validateSingleMeshPart(rootInstance, v, object)
	else
		local entry = Constants.ASSET_TYPE_INFO[assetType]
		if not entry then
			return
		end
		for childName in pairs(entry.subParts) do
			local child = rootInstance:FindFirstChild(childName)
			if child then
				validateSingleMeshPart(child, v, object)
			end
		end
	end
end

return MeshSizePropertyCorrect