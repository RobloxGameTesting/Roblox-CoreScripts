local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateEmissiveMapAllowed = require(Package.flags.getFFlagUGCValidateEmissiveMapAllowed)
local getFFlagUGCValidateDecalBlockEmissives = require(Package.flags.getFFlagUGCValidateDecalBlockEmissives)

local EmissiveMapAllowed = {}

EmissiveMapAllowed.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.MAKEUP,
}
EmissiveMapAllowed.requiredData = {
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.rootInstance,
}

function EmissiveMapAllowed.fflag()
	return getFFlagUGCValidateEmissiveMapAllowed() or getFFlagUGCValidateDecalBlockEmissives()
end
EmissiveMapAllowed.expectedFailures = {}

local function hasEmissiveMask(p): boolean -- 2 equivalent calls inferred from this helper
	return p.EmissiveMaskContent.SourceType ~= Enum.ContentSourceType.None
end

local function isDecalEmissive(decal)
	local emissiveTint = decal.EmissiveTint

	return hasEmissiveMask(decal) -- inferred equivalent call
		or math.abs(decal.EmissiveStrength - 1) > 0.00001
		or math.abs(emissiveTint.R - 1) > 0.00001
		or math.abs(emissiveTint.G - 1) > 0.00001
		or math.abs(emissiveTint.B - 1) > 0.00001
end

local function reportEmissiveDecals(call, descendants)
	for _, decal in descendants do
		if decal:IsA("Decal") and isDecalEmissive(decal) then
			call:fail(ErrorSourceStrings.Keys.EmissiveMap_NotAllowedOnDecal, {
				InstancePath = decal:GetFullName(),
			})
		end
	end
end

local function reportInExperienceEmissive(call, descendants, consumerConfig)
	local flag = consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC
		or consumerConfig.backendConfigs.universeId ~= nil
	if not flag then
		return
	end

	for _, surfaceAppearance in descendants do
		if surfaceAppearance:IsA("SurfaceAppearance") and hasEmissiveMask(surfaceAppearance) then -- inferred equivalent call
			call:fail(ErrorSourceStrings.Keys.EmissiveMap_NotAllowedInExperience)
			return
		end
	end
end

function EmissiveMapAllowed.run(object, p)
	local rootInstance = p.rootInstance
	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	if getFFlagUGCValidateDecalBlockEmissives() then
		reportEmissiveDecals(object, descendants)
	end
	if getFFlagUGCValidateEmissiveMapAllowed() then
		reportInExperienceEmissive(object, descendants, p.consumerConfig)
	end
end

return EmissiveMapAllowed