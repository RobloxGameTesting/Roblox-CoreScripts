local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local BoundsCalculator = require(Package.util.BoundsCalculator)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)

local getFFlagUGCValidateHeadAboveTorso = require(Package.flags.getFFlagUGCValidateHeadAboveTorso)

local SharedDataMember = ValidationEnums.SharedDataMember

local ExtentsWithinParent = {}

ExtentsWithinParent.categories = { ValidationEnums.UploadCategory.TORSO_AND_LIMBS }
if getFFlagUGCValidateHeadAboveTorso() then
	table.insert(ExtentsWithinParent.categories, ValidationEnums.UploadCategory.FULL_BODY)
end
ExtentsWithinParent.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
}
ExtentsWithinParent.conditionalData = { SharedDataMember.renderMeshesData }
if getFFlagUGCValidateHeadAboveTorso() then
	table.insert(ExtentsWithinParent.conditionalData, SharedDataMember.fullBodyPartsMetrics)
end
ExtentsWithinParent.expectedFailures = {}

local assetTypeSet = {
	[Enum.AssetType.Torso] = true,
	[Enum.AssetType.LeftArm] = true,
	[Enum.AssetType.RightArm] = true,
	[Enum.AssetType.RightLeg] = true,
	[Enum.AssetType.LeftLeg] = true,
}

local childNameSet = { UpperTorso = true }

local assetTypeSet2 = {
	[Enum.AssetType.LeftLeg] = true,
	[Enum.AssetType.RightLeg] = true,
}

local function validateBasedOnBBoxes(p, p2, byName, attachmentName: string, call)
	local boundsData = byName[p.Name].boundsData
	local boundsData2 = byName[p2.Name].boundsData
	local flag = true

	if boundsData2.maxOverall and boundsData.maxOverall and boundsData2.maxOverall.Y > boundsData.maxOverall.Y then
		call:fail(ErrorSourceStrings.Keys.Extents_PartAboveParent, {
			lowerPart = p2.Name,
			upperPart = p.Name,
			attachmentName = attachmentName,
		}, p2)
		flag = false
	end

	if boundsData.minOverall and boundsData2.minOverall and boundsData.minOverall.Y < boundsData2.minOverall.Y then
		call:fail(ErrorSourceStrings.Keys.Extents_ParentBelowPart, {
			upperPart = p.Name,
			lowerPart = p2.Name,
			attachmentName = attachmentName,
		}, p)
		flag = false
	end

	return flag
end

local function validateBasedOnAttachmentYPos(instance, instance2, attachmentName: string, call)
	local child = instance2:FindFirstChild(attachmentName, R15plusUtils.checkFlagEnabledForAllowHrd())
	local child2 = instance:FindFirstChild(attachmentName, R15plusUtils.checkFlagEnabledForAllowHrd())
	if not child or not child2 then
		return
	end

	local size = instance2.Size
	local size2 = instance.Size

	local position = getAttachmentCFrameInPartSpace(child).Position
	local position2 = getAttachmentCFrameInPartSpace(child2).Position

	local y = (size / 2 - position).Y
	local y2 = (size / 2 + position).Y
	local y3 = (size2 / 2 - position2).Y
	local y4 = (size2 / 2 + position2).Y

	if y > y3 then
		call:fail(ErrorSourceStrings.Keys.Extents_PartAboveParent, {
			lowerPart = instance2.Name,
			upperPart = instance.Name,
			attachmentName = attachmentName,
		}, instance2)
	end

	if y2 < y4 then
		call:fail(ErrorSourceStrings.Keys.Extents_ParentBelowPart, {
			upperPart = instance.Name,
			lowerPart = instance2.Name,
			attachmentName = attachmentName,
		}, instance)
	end
end

local function validateHeadAboveTorso(call, data)
	local fullBodyPartsMetrics = data.fullBodyPartsMetrics
	if not fullBodyPartsMetrics or not next(fullBodyPartsMetrics) then
		return
	end

	local fullBodyPartsMetric = fullBodyPartsMetrics[Constants.NAMED_R15_BODY_PARTS.Head]
	local fullBodyPartsMetric2 = fullBodyPartsMetrics[Constants.NAMED_R15_BODY_PARTS.UpperTorso]
	if not fullBodyPartsMetric or not fullBodyPartsMetric2 then
		return
	end

	local boundsData = fullBodyPartsMetric.boundsData
	local boundsData2 = fullBodyPartsMetric2.boundsData

	if not (boundsData.maxOverall and boundsData.minOverall and boundsData2.maxOverall and boundsData2.minOverall) then
		return
	end

	local child = data.rootInstance:FindFirstChild(Constants.NAMED_R15_BODY_PARTS.Head)

	if boundsData.minOverall.Y < boundsData2.minOverall.Y then
		call:fail(
			ErrorSourceStrings.Keys.Extents_ParentBelowPart,
			{ upperPart = "Head", lowerPart = "UpperTorso", attachmentName = "NeckRigAttachment" },
			child
		)
	end

	local midpointY = (boundsData.maxOverall.Y + boundsData.minOverall.Y) / 2
	local midpointZ = (boundsData.maxOverall.Z + boundsData.minOverall.Z) / 2
	local flag = midpointY > boundsData2.maxOverall.Y
	local flag2 = midpointZ < boundsData2.minOverall.Z
	if not flag and not flag2 then
		call:fail(ErrorSourceStrings.Keys.Extents_HeadBelowTorso, {}, child)
	end
end

function ExtentsWithinParent.run(object, data)
	local uploadCategory = data.uploadCategory

	if uploadCategory == ValidationEnums.UploadCategory.FULL_BODY then
		if getFFlagUGCValidateHeadAboveTorso() then
			validateHeadAboveTorso(object, data)
		end
		return
	end

	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType

	if not assetTypeSet[assetType] then
		return
	end

	local entry = Constants.ASSET_TYPE_INFO[assetType]
	if not entry then
		return
	end

	local renderMeshesData = data.renderMeshesData
	if not renderMeshesData then
		return
	end

	local individualAssetPartsDataFromData, _, v = BoundsCalculator.calculateIndividualAssetPartsDataFromData(
		rootInstance,
		assetType,
		renderMeshesData
	)
	if not individualAssetPartsDataFromData then
		object:fetchError("Failed to calculate asset bounds data for extents check on " .. assetType.Name)
		return
	end

	for childName, subPart in pairs(entry.subParts) do
		local childName2 = Constants.BODYPART_TO_PARENT[childName]
		if childName2 == nil then
			continue
		end

		local child = rootInstance:FindFirstChild(childName)
		local rootInstanceChild = rootInstance:FindFirstChild(childName2)
		if not child or not rootInstanceChild then
			continue
		end

		local currentChild, currentChild2 = rootInstanceChild, child
		if childNameSet[childName] then
			currentChild = child
			currentChild2 = rootInstanceChild
		end

		local name = subPart.rigAttachmentToParent.name

		local result = true
		if v[currentChild.Name] and v[currentChild2.Name] then
			result = validateBasedOnBBoxes(currentChild, currentChild2, v, name, object)
		end

		if result and assetTypeSet2[assetType] then
			validateBasedOnAttachmentYPos(currentChild, currentChild2, name, object)
		end
	end
end

return ExtentsWithinParent