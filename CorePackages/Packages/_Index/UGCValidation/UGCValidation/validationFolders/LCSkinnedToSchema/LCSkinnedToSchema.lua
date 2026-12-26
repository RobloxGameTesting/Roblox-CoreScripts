local UGCValidationService = game:GetService("UGCValidationService")
local Package = script.Parent.Parent.Parent
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local LCSkinnedToSchema = {}

LCSkinnedToSchema.fflag = require(Package.flags.getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning)
LCSkinnedToSchema.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
LCSkinnedToSchema.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

function LCSkinnedToSchema.run(call, data)
	local handle = data.rootInstance:FindFirstChild("Handle")
	local renderMeshesDataHandle = data.renderMeshesData.Handle

	if handle == nil or renderMeshesDataHandle == nil then
		error("Schema should have ensured data exists for handle")
	end

	local boneNames = {}
	for _, bone in renderMeshesDataHandle.editable:GetBones() do
		table.insert(boneNames, renderMeshesDataHandle.editable:GetBoneName(bone))
	end

	local jointNames = { UGCValidationService:GetSkinnedJointNamesFromEditableMesh(renderMeshesDataHandle.editable) }

	local editableMeshSkinningTransferJointsInfo = UGCValidationService:GetEditableMeshSkinningTransferJointsInfo(renderMeshesDataHandle.editable)

	local wrapLayer = handle:FindFirstChildOfClass("WrapLayer")
	assert(wrapLayer, "WrapLayer not found on handle")
	local isEnabledOverride = wrapLayer.AutoSkin == Enum.WrapLayerAutoSkin.EnabledOverride

	call:setReportingInstance(handle)

	for _, jointName in boneNames do
		if Constants.ALLOWED_SKINNING_TRANSFER_JOINT_NAMES[jointName] then
			if not isEnabledOverride then
				call:fail(ErrorSourceStrings.Keys.AccessorySkinning_TransferJointWithoutAutoSkin, {
					jointName = jointName,
				})
			end
		elseif not Constants.R15_STANDARD_JOINT_NAMES[jointName] then
			call:fail(ErrorSourceStrings.Keys.AccessorySkinning_ExtraJoint, {
				jointName = jointName,
			})
		end
	end

	for _, v in editableMeshSkinningTransferJointsInfo do
		if not v then
			call:fail(ErrorSourceStrings.Keys.AccessorySkinning_WeightNotFull)
			break
		end
	end

	if Constants.SkinningTransferRequiredTypes[data.uploadEnum.assetType] then
		if not isEnabledOverride then
			call:fail(ErrorSourceStrings.Keys.AccessorySkinning_RequiredSkinningTransfer, {
				assetType = data.uploadEnum.assetType.Name,
			})
		end

		for requiredJointName, _ in Constants.ALLOWED_SKINNING_TRANSFER_JOINT_NAMES do
			if table.find(jointNames, requiredJointName) == nil then
				call:fail(ErrorSourceStrings.Keys.AccessorySkinning_MissingTransferJoint, {
					assetType = data.uploadEnum.assetType.Name,
					requiredJointName = requiredJointName,
				})
			end
		end

		for _, jointName in jointNames do
			if Constants.R15_STANDARD_JOINT_NAMES[jointName] then
				local keys = {}
				for key, _ in Constants.ALLOWED_SKINNING_TRANSFER_JOINT_NAMES do
					table.insert(keys, key)
				end
				call:fail(ErrorSourceStrings.Keys.AccessorySkinning_NotLeaderOrFollower, {
					jointName = jointName,
					validJointNameList = table.concat(keys, ", "),
				})
			end
		end
	end
end

return LCSkinnedToSchema