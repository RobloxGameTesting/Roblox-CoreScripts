local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local Constants = require(Package.Constants)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local BoundsCalculator = require(Package.util.BoundsCalculator)
local BoundsDataUtils = require(Package.util.BoundsDataUtils)
local MeshSpaceUtils = require(Package.util.MeshSpaceUtils)
local prettyPrintVector3 = require(Package.util.prettyPrintVector3)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)

local getFStringUGCValidationAttachmentErrorLink = require(Package.flags.getFStringUGCValidationAttachmentErrorLink)

local AttachmentBoundsValid = {}

AttachmentBoundsValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
AttachmentBoundsValid.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
	ValidationEnums.SharedDataMember.consumerConfig,
}
AttachmentBoundsValid.conditionalData = { ValidationEnums.SharedDataMember.renderMeshesData }
AttachmentBoundsValid.expectedFailures = {}

local function validateInMeshSpace(child, instance, bounds, p, call, flag: boolean)
	local product = p.cframe * getAttachmentCFrameInPartSpace(child)
	local boundsCenters = BoundsDataUtils.calculateBoundsCenters(p.boundsData)
	local boundsDimensions = BoundsDataUtils.calculateBoundsDimensions(p.boundsData)
	if not boundsCenters or not boundsDimensions then
		call:fail(ErrorSourceStrings.Keys.AttachmentBoundsCalculationFailed, {
			AttachmentName = child.Name,
			PartName = instance.Name,
		})
		return
	end
	local difference = product.Position - boundsCenters
	local ratio = difference / (boundsDimensions / 2)

	local min = bounds.min
	local max = bounds.max
	for _, key in { "X", "Y", "Z" } do
		if ratio[key] < min[key] or ratio[key] > max[key] then
			local clampedAttachment = MeshSpaceUtils.clampAttachmentToBounds(child, p, bounds, 0.001)

			local attachmentOutOfBounds
			if flag then
				attachmentOutOfBounds = ErrorSourceStrings.Keys.RigAttachmentOutOfBounds
			else
				attachmentOutOfBounds = ErrorSourceStrings.Keys.AccessoryAttachmentOutOfBounds
			end
			call:fail(attachmentOutOfBounds, {
				AttachmentName = child.Name,
				PartName = instance.Name,
				CurrentPosition = prettyPrintVector3(child.CFrame.Position, 3),
				ClosestValidPosition = prettyPrintVector3(clampedAttachment.Position, 3),
				HelpLink = getFStringUGCValidationAttachmentErrorLink(),
			})
			return
		end
	end
end

local function checkAll(instance, p, p2, object)
	local child = instance:FindFirstChild(
		p.rigAttachmentToParent.name,
		R15plusUtils.checkFlagEnabledForAllowHrd()
	)
	if not child then
		return
	end

	validateInMeshSpace(
		child,
		instance,
		p.rigAttachmentToParent.bounds,
		p2,
		object,
		true
	)

	for k, otherAttachment in pairs(p.otherAttachments) do
		local child2 = instance:FindFirstChild(k, R15plusUtils.checkFlagEnabledForAllowHrd())
		if child2 then
			validateInMeshSpace(
				child2,
				instance,
				otherAttachment.bounds,
				p2,
				object,
				string.find(k, "RigAttachment$") ~= nil
			)
		end
	end
end

function AttachmentBoundsValid.run(call, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType

	local entry = Constants.ASSET_TYPE_INFO[assetType]
	if not entry then
		return
	end

	local editableMeshes = {}
	if data.renderMeshesData then
		local descendants = rootInstance:GetDescendants()
		table.insert(descendants, rootInstance)
		for _, descendant in descendants do
			local entry2 = data.renderMeshesData[descendant.Name]
			if entry2 and entry2.editable then
				editableMeshes[descendant] = { MeshId = { instance = entry2.editable, created = false } }
			end
		end
	end

	local isBackend = data.consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend

	local v = {
		assetTypeEnum = assetType,
		isServer = isBackend,
		editableMeshes = editableMeshes,
	}

	local individualAssetPartsData, _, v2 = BoundsCalculator.calculateIndividualAssetPartsData(rootInstance, v)
	if not individualAssetPartsData then
		call:fail(ErrorSourceStrings.Keys.AttachmentBoundsAssetCalculationFailed, {
			InstancePath = rootInstance:GetFullName(),
		})
		return
	end

	if Enum.AssetType.DynamicHead == assetType then
		local entry2 = v2[rootInstance.Name]
		if entry2 then
			checkAll(rootInstance, entry.subParts.Head, entry2, call)
		end
	else
		for childName, subPart in pairs(entry.subParts) do
			local child = rootInstance:FindFirstChild(childName)
			if not child then
				continue
			end

			local entry2 = v2[childName]
			if entry2 then
				checkAll(child, subPart, entry2, call)
			end
		end
	end
end

return AttachmentBoundsValid