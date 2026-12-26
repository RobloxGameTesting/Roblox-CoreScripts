local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local BoundsDataUtils = require(Package.util.BoundsDataUtils)
local BoundsCalculator = require(Package.util.BoundsCalculator)

local getFFlagUGCValidateHeadAboveTorso = require(Package.flags.getFFlagUGCValidateHeadAboveTorso)
local GetFStringUGCValidateLegHipAttachmentRange = require(Package.flags.GetFStringUGCValidateLegHipAttachmentRange)

local GetFStringUGCValidateAllowedLegOverlapMultiplier = require(Package.flags.GetFStringUGCValidateAllowedLegOverlapMultiplier)

local LegsSeparated = {}

LegsSeparated.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.FULL_BODY,
}

LegsSeparated.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.renderMeshesData,
}

if getFFlagUGCValidateHeadAboveTorso() then
	LegsSeparated.conditionalData = { ValidationEnums.SharedDataMember.fullBodyPartsMetrics }
end

LegsSeparated.expectedFailures = {}

local function validateAttachmentPosition(call, rootInstance, assetType)
	if assetType == Enum.AssetType.RightLeg then
		local product = rootInstance.RightUpperLeg.Size.X * GetFStringUGCValidateLegHipAttachmentRange.asNumber()
		if product < rootInstance.RightUpperLeg.RightHipRigAttachment.CFrame.Position.X then
			call:fail(ErrorSourceStrings.Keys.LegsSeparated_HipAttachmentOutOfRange, {
				attachmentPath = "RightUpperLeg.RightHipRigAttachment.CFrame.Position.X",
				currentValue = string.format(
					"%.2f",
					rootInstance.RightUpperLeg.RightHipRigAttachment.CFrame.Position.X
				),
				comparison = "greater than",
				cutoff = string.format("%.2f", product),
			})
		end
	elseif assetType == Enum.AssetType.LeftLeg then
		local product = -rootInstance.LeftUpperLeg.Size.X * GetFStringUGCValidateLegHipAttachmentRange.asNumber()
		if product > rootInstance.LeftUpperLeg.LeftHipRigAttachment.CFrame.Position.X then
			call:fail(ErrorSourceStrings.Keys.LegsSeparated_HipAttachmentOutOfRange, {
				attachmentPath = "LeftUpperLeg.LeftHipRigAttachment.CFrame.Position.X",
				currentValue = string.format("%.2f", rootInstance.LeftUpperLeg.LeftHipRigAttachment.CFrame.Position.X),
				comparison = "less than",
				cutoff = string.format("%.2f", product),
			})
		end
	end
end

local function calculateBounds(dict, items)
	local bounds = {}
	for _, item in items do
		bounds = BoundsDataUtils.combineBounds(bounds, dict[item].boundsData)
	end
	return bounds
end

local function buildEditableMeshesFromSharedData(data)
	local editableMeshesFromSharedData = {}
	for childName, v in data.renderMeshesData do
		local child = data.rootInstance:FindFirstChild(childName, true)
		if child and v.editable then
			editableMeshesFromSharedData[child] = { MeshId = { instance = v.editable, created = false } }
		end
	end
	return editableMeshesFromSharedData
end

local function createAllBodyPartsFromRootInstance(rootInstance)
	local partsByName = {}
	for _, part in rootInstance:GetChildren() do
		if part:IsA("MeshPart") then
			partsByName[part.Name] = part
		end
	end
	return partsByName
end

local function checkLegOverlap(call, p)
	local bounds = calculateBounds(p, {
		Constants.NAMED_R15_BODY_PARTS.LeftUpperLeg,
		Constants.NAMED_R15_BODY_PARTS.LeftLowerLeg,
		Constants.NAMED_R15_BODY_PARTS.LeftFoot,
	})
	local boundsCenters = BoundsDataUtils.calculateBoundsCenters(bounds)
	local boundsDimensions = BoundsDataUtils.calculateBoundsDimensions(bounds)

	local bounds2 = calculateBounds(p, {
		Constants.NAMED_R15_BODY_PARTS.RightUpperLeg,
		Constants.NAMED_R15_BODY_PARTS.RightLowerLeg,
		Constants.NAMED_R15_BODY_PARTS.RightFoot,
	})
	local boundsCenters2 = BoundsDataUtils.calculateBoundsCenters(bounds2)
	local boundsDimensions2 = BoundsDataUtils.calculateBoundsDimensions(bounds2)

	if not (boundsCenters and boundsDimensions and boundsCenters2 and boundsDimensions2) then
		return
	end

	local dx = boundsCenters2.X - boundsCenters.X
	local midpointX = (boundsDimensions.X + boundsDimensions2.X) * 0.5
	local difference = midpointX - dx
	if difference <= 0 then
		return
	end
	local product = boundsDimensions.X * GetFStringUGCValidateAllowedLegOverlapMultiplier.asNumber()
	local product2 = boundsDimensions2.X * GetFStringUGCValidateAllowedLegOverlapMultiplier.asNumber()
	if difference > product or difference > product2 then
		call:fail(ErrorSourceStrings.Keys.LegsSeparated_LegsOverlap, {
			overlap = string.format("%.2f", difference),
			leftMax = string.format("%.2f", product),
			rightMax = string.format("%.2f", product2),
		})
	end
end

local function validateFullBodySeparation(call, data)
	if getFFlagUGCValidateHeadAboveTorso() then
		local fullBodyPartsMetrics = data.fullBodyPartsMetrics
		if not fullBodyPartsMetrics or not next(fullBodyPartsMetrics) then
			return
		end
		checkLegOverlap(call, fullBodyPartsMetrics)
	else
		local allBodyPartsFromRootInstance = createAllBodyPartsFromRootInstance(data.rootInstance)
		local editableMeshesFromSharedData = buildEditableMeshesFromSharedData(data)
		local v = {
			isServer = data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.Backend,
			editableMeshes = editableMeshesFromSharedData,
		}

		local individualFullBodyPartsData, list, v2 = BoundsCalculator.calculateIndividualFullBodyPartsData(
			allBodyPartsFromRootInstance,
			v,
			nil,
			false
		)
		if not individualFullBodyPartsData then
			call:fail(ErrorSourceStrings.Keys.LegsSeparated_BoundsCalculationFailed, {
				details = if list then table.concat(list, "; ") else "Unknown error",
			})
			return
		end
		checkLegOverlap(call, v2)
	end
end

local function getAssetTypeFromUploadEnum(data) -- 1 equivalent call inferred from this helper
	if data.uploadEnum and data.uploadEnum.assetType then
		return data.uploadEnum.assetType
	end
	return nil
end

function LegsSeparated.run(object, data)
	local uploadCategory = data.uploadCategory

	if uploadCategory == ValidationEnums.UploadCategory.FULL_BODY then
		validateFullBodySeparation(object, data)
		return
	end
	local assetType = getAssetTypeFromUploadEnum(data) -- inferred equivalent call
	if not assetType then
		return
	end

	if assetType ~= Enum.AssetType.RightLeg and assetType ~= Enum.AssetType.LeftLeg then
		return
	end

	validateAttachmentPosition(object, data.rootInstance, assetType)
end

return LegsSeparated