local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local getFFlagUGCValidateVersionedContentIds = require(Package.flags.getFFlagUGCValidateVersionedContentIds)

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local ParseContentIds = require(Package.util.ParseContentIds)
local pcallDeferred = require(Package.util.pcallDeferred)

local HSRMeshIdsMatch = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
		ValidationEnums.UploadCategory.LAYERED_CLOTHING,
		ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	},
	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.consumerConfig,
		ValidationEnums.SharedDataMember.hsrAssets,
	},
	expectedFailures = {},
}
local function validateHSRStructure(hsrAsset, wrapLayer, call)
	if #hsrAsset ~= 1 then
		call:fail(ErrorSourceStrings.Keys.HSRAssetInvalidRoot, {
			InstancePath = wrapLayer:GetFullName(),
		})
		return nil
	end

	local hiddenSurfaceRemovalAsset = hsrAsset[1]
	if not hiddenSurfaceRemovalAsset:IsA("HiddenSurfaceRemovalAsset") then
		call:fail(ErrorSourceStrings.Keys.HSRAssetInvalidRoot, {
			InstancePath = wrapLayer:GetFullName(),
		})
		return nil
	end

	if #hiddenSurfaceRemovalAsset:GetDescendants() > 0 then
		call:fail(ErrorSourceStrings.Keys.HSRAssetHasChildren, {
			InstancePath = wrapLayer:GetFullName(),
		})
		return nil
	end

	return hiddenSurfaceRemovalAsset
end

function HSRMeshIdsMatch.run(call, data)
	if data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC then
		return
	end

	local isBackend = data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.Backend

	local descendants = data.rootInstance:GetDescendants()
	table.insert(descendants, data.rootInstance)

	for _, wrapLayer in descendants do
		if not wrapLayer:IsA("WrapLayer") then
			continue
		end

		local hsrAssetId = wrapLayer.HSRAssetId

		if not hsrAssetId or hsrAssetId == "" then
			if isBackend then
				call:fail(ErrorSourceStrings.Keys.HSRAssetIdRequired, {
					InstancePath = wrapLayer:GetFullName(),
				})
			end
		else
			local key

			if getFFlagUGCValidateVersionedContentIds() then
				local contentId, v = ParseContentIds.tryParseContentId(hsrAssetId)
				key = if contentId then ParseContentIds.getReferenceKey(contentId, v) else nil
			else
				key = ParseContentIds.tryGetAssetIdFromContentId(hsrAssetId)
			end
			if not key then
				call:fail(ErrorSourceStrings.Keys.HSRAssetIdInvalidUrl, {
					InstancePath = wrapLayer:GetFullName(),
				})
			else
				local hsrAsset = data.hsrAssets[key]
				if hsrAsset then
					local hiddenSurfaceRemovalAsset = validateHSRStructure(hsrAsset, wrapLayer, call)
					if hiddenSurfaceRemovalAsset then
						local success, result = pcallDeferred(function()
							return UGCValidationService:ValidateHSRMeshIds(wrapLayer, hiddenSurfaceRemovalAsset)
						end, {})

						if not success then
							call:fail(ErrorSourceStrings.Keys.HSRMeshIdValidationError, {
								InstancePath = wrapLayer:GetFullName(),
							})
						elseif not result then
							call:fail(ErrorSourceStrings.Keys.HSRMeshIdsMismatch, {
								InstancePath = wrapLayer:GetFullName(),
							})
						end
					end
				end
			end
		end
	end
end

return HSRMeshIdsMatch