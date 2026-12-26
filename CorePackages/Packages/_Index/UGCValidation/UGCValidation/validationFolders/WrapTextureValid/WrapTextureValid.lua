local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local WrapTargetCageUVReferenceValues = require(Package.WrapTargetCageUVReferenceValues)
local createEditableInstancesForContext = require(Package.util.createEditableInstancesForContext)

local getFFlagUGCValidationAllowFullVaas = require(Package.flags.getFFlagUGCValidationAllowFullVaas)
local getFFlagUGCValidateTransitionMakeupBounds = require(Package.flags.getFFlagUGCValidateTransitionMakeupBounds)

local sourceSet = {
	Publish = true,
	Backend = true,
	Internal = true,
	InExpServer = true,
}
local sourceSet2 = {
	InExpServer = true,
	InExpClient = true,
}

local vector2 = Vector2.new(3.28941798, 0.313124001)
local vector2_2 = Vector2.new(3.71058202, 0.734287024)

local WrapTextureValid = {}

WrapTextureValid.categories = { ValidationEnums.UploadCategory.MAKEUP }

WrapTextureValid.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.consumerConfig,
}

WrapTextureValid.expectedFailures = {}

function WrapTextureValid.run(call, p)
	local rootInstance = p.rootInstance
	local wrapTextureTransfer = rootInstance:FindFirstChildOfClass("WrapTextureTransfer")
	if wrapTextureTransfer == nil then
		error(string.format("WrapTextureTransfer child not found for %s", rootInstance.Name))
	end

	local consumerConfig = p.consumerConfig

	local v
	if getFFlagUGCValidationAllowFullVaas() and consumerConfig.isVaaS then
		v = consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend
	else
		v = sourceSet[consumerConfig.source] == true
	end

	local flag = sourceSet2[consumerConfig.source] == true

	call:setReportingInstance(wrapTextureTransfer)

	local referenceCageMeshContent = wrapTextureTransfer.ReferenceCageMeshContent
	local flag2 = referenceCageMeshContent.Uri ~= nil and referenceCageMeshContent.Uri ~= ""

	local preloadedEditableMeshes = p.consumerConfig.preloadedEditableMeshes
	local editableInstanceInfo, v2 = createEditableInstancesForContext.getEditableInstanceInfo(
		referenceCageMeshContent,
		preloadedEditableMeshes,
		"EditableMesh",
		flag
	)

	if not editableInstanceInfo or not v2 or not v2.instance then
		if flag2 then
			if v then
				call:forceError(
					string.format("Failed to load ReferenceCageContent for %s", wrapTextureTransfer:GetFullName())
				)
			end
			call:fail(ErrorSourceStrings.Keys.WrapTexture_FailedToLoadCage, {
				instanceName = wrapTextureTransfer:GetFullName(),
			})
		else
			call:fail(ErrorSourceStrings.Keys.WrapTexture_NoCage, {
				instanceName = wrapTextureTransfer:GetFullName(),
			})
		end

		return
	end

	local instance = v2.instance

	local success, result = pcall(function()
		return UGCValidationService:ValidateEditableMeshUVValuesInReference(
			WrapTargetCageUVReferenceValues.Head,
			instance
		)
	end)

	if not success then
		if v then
			call:forceError(
				string.format(
					"Failed to load UVs for '%s'. Make sure the UV map exists and try again.",
					wrapTextureTransfer:GetFullName()
				)
			)
		end
		call:fail(ErrorSourceStrings.Keys.WrapTexture_FailedToLoadUV, {
			instanceName = wrapTextureTransfer:GetFullName(),
		})
		return
	end

	if not result then
		call:fail(ErrorSourceStrings.Keys.WrapTexture_InvalidUV, {
			instanceName = wrapTextureTransfer:GetFullName(),
		})
		return
	end

	local MAKEUP_INFO = Constants.MAKEUP_INFO

	local fuzzyEq = false
	if getFFlagUGCValidateTransitionMakeupBounds() then
		fuzzyEq = wrapTextureTransfer.UVMinBound:FuzzyEq(vector2) and wrapTextureTransfer.UVMaxBound:FuzzyEq(vector2_2)
	end

	if not fuzzyEq then
		if not wrapTextureTransfer.UVMinBound:FuzzyEq(MAKEUP_INFO.WrapTextureTransferUVBounds.MinBound) then
			call:fail(ErrorSourceStrings.Keys.WrapTexture_InvalidMinBound, {
				instanceName = wrapTextureTransfer:GetFullName(),
				actual = tostring(wrapTextureTransfer.UVMinBound),
				expected = tostring(MAKEUP_INFO.WrapTextureTransferUVBounds.MinBound),
			})
			return
		end
		if not wrapTextureTransfer.UVMaxBound:FuzzyEq(MAKEUP_INFO.WrapTextureTransferUVBounds.MaxBound) then
			call:fail(ErrorSourceStrings.Keys.WrapTexture_InvalidMaxBound, {
				instanceName = wrapTextureTransfer:GetFullName(),
				actual = tostring(wrapTextureTransfer.UVMaxBound),
				expected = tostring(MAKEUP_INFO.WrapTextureTransferUVBounds.MaxBound),
			})
			if getFFlagUGCValidateTransitionMakeupBounds() then
				return
			end
		end
	end

	if getFFlagUGCValidateTransitionMakeupBounds() and v then
		if fuzzyEq then
			call:setTelemetryContext("makeupBounds=Old")
		else
			call:setTelemetryContext("makeupBounds=New")
		end
	end
end

return WrapTextureValid