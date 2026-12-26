local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateCurveAnimAttributes = require(Package.flags.getFFlagUGCValidateCurveAnimAttributes)
local getFFlagUGCValidateMakeupCategoryParity = require(Package.flags.getFFlagUGCValidateMakeupCategoryParity)
local getFFlagUGCValidateR15FixedAttributes = require(Package.flags.getFFlagUGCValidateR15FixedAttributes)

game:DefineFastFlag("UGCValidateAllowEmoteAttributes", false)

local AttributesAllowed = {}

local v = {
	[Constants.EmoteIsUGCAttributeName] = true,
	[Constants.EmoteMaxPartTranslationAttributeName] = true,
}

if getFFlagUGCValidateMakeupCategoryParity() then
	AttributesAllowed.categories = Constants.AllAssetUploadCategories
else
	AttributesAllowed.categories = Constants.AllAssetUploadCategoriesIncludingMakeup
end
AttributesAllowed.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.hsrAssets,
}

if getFFlagUGCValidateCurveAnimAttributes() then
	table.insert(AttributesAllowed.requiredData, ValidationEnums.SharedDataMember.curveAnimations)
end
AttributesAllowed.expectedFailures = {}

local function hasOnlyAllowedAttribute(attributes, flag: boolean, value): boolean
	for k, text in attributes do
		if flag and k == Constants.AlternateMeshIdAttributeName or value and value[k] then
			continue
		end

		if k ~= Constants.GUIDAttributeName then
			return false
		end

		if typeof(text) ~= "string" then
			return false
		end

		if string.len(text) > Constants.GUIDAttributeMaxLength then
			return false
		end
	end
	return true
end

local function reportInstanceWithDisallowedAttributes(call, instance) -- 2 equivalent calls inferred from this helper
	call:fail(ErrorSourceStrings.Keys.NoAttributes, {
		RootInstanceName = instance.Name,
		InstanceNameList = instance:GetFullName(),
	})
end

local function walkInstanceTree(object, instance, flag: boolean, p)
	if not hasOnlyAllowedAttribute(instance:GetAttributes(), flag, p) then
		reportInstanceWithDisallowedAttributes(object, instance) -- inferred equivalent call
	end

	for _, descendant in instance:GetDescendants() do
		if
			(not flag or not descendant:GetAttribute(Constants.AlternateMeshIdAttributeName))
			and next(descendant:GetAttributes()) ~= nil
		then
			reportInstanceWithDisallowedAttributes(object, descendant) -- inferred equivalent call
		end
	end
end

function AttributesAllowed.run(object, data)
	local flag = data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC

	walkInstanceTree(object, data.rootInstance, flag)

	if
		getFFlagUGCValidateR15FixedAttributes()
		and data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.Backend
		and data.r15LegacyDuplicateRoot ~= nil
	then
		walkInstanceTree(object, data.r15LegacyDuplicateRoot, flag)
	end

	for _, hsrAsset in data.hsrAssets do
		for _, instance in hsrAsset do
			walkInstanceTree(object, instance, flag)
		end
	end

	if getFFlagUGCValidateCurveAnimAttributes() then
		local v2
		if
			game:GetFastFlag("UGCValidateAllowEmoteAttributes")
			and data.uploadCategory == ValidationEnums.UploadCategory.EMOTE_ANIMATION
		then
			v2 = v
		end

		for _, curveAnimation in data.curveAnimations do
			walkInstanceTree(object, curveAnimation, flag, v2)
		end
	end
end

return AttributesAllowed