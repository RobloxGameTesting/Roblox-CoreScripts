local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local TexturePackUtils = require(Package.util.TexturePackUtils)

local getFFlagUGCValidateTexturePack = require(Package.flags.getFFlagUGCValidateTexturePack)
local getFFlagUGCValidateTexturePackOnRCCOnly = require(Package.flags.getFFlagUGCValidateTexturePackOnRCCOnly)
local getFFlagUGCValidationAllowFullVaas = require(Package.flags.getFFlagUGCValidationAllowFullVaas)

local sourceSet = {
	Publish = true,
	Backend = true,
	InExpServer = true,
	Internal = true,
}

local sourceSet2 = {
	InExpServer = true,
	InExpClient = true,
}

local TexturePackConsistent = {}

TexturePackConsistent.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}

TexturePackConsistent.requiredData = {}

TexturePackConsistent.expectedFailures = {}

function TexturePackConsistent.run(call, data)
	if not getFFlagUGCValidateTexturePack() then
		return
	end

	local rootInstance = data.rootInstance
	local consumerConfig = data.consumerConfig

	if sourceSet2[consumerConfig.source] == true then
		return
	end

	local v
	if getFFlagUGCValidationAllowFullVaas() and consumerConfig.isVaaS then
		v = consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend
	else
		v = sourceSet[consumerConfig.source] == true
	end

	local uploadCategory = data.uploadCategory
	local flag = uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
		or uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD

	if getFFlagUGCValidateTexturePackOnRCCOnly() then
		if v then
			local surfaceAppearancesMissingTexturePacks = TexturePackUtils.findSurfaceAppearancesMissingTexturePacks(
				rootInstance,
				flag
			)
			for _, surfaceAppearancesMissingTexturePack in surfaceAppearancesMissingTexturePacks do
				call:fail(
					ErrorSourceStrings.Keys.TexturePackInvalidURL,
					{
						SurfaceAppearanceName = surfaceAppearancesMissingTexturePack:GetFullName(),
					},
					surfaceAppearancesMissingTexturePack
				)
			end
		end
	else
		local surfaceAppearancesMissingTexturePacks = TexturePackUtils.findSurfaceAppearancesMissingTexturePacks(
			rootInstance,
			flag
		)
		for _, surfaceAppearancesMissingTexturePack in surfaceAppearancesMissingTexturePacks do
			call:fail(
				ErrorSourceStrings.Keys.TexturePackInvalidURL,
				{
					SurfaceAppearanceName = surfaceAppearancesMissingTexturePack:GetFullName(),
				},
				surfaceAppearancesMissingTexturePack
			)
		end
	end

	for _, surfaceAppearance in TexturePackUtils.findSurfaceAppearancesWithTexturePacks(rootInstance) do
		local success, result = pcall(function()
			return UGCValidationService:DoesSurfaceAppearanceMatchTexturePackAsync(surfaceAppearance)
		end)

		if not success then
			if v then
				call:forceError(
					`Failed to download TexturePack for SurfaceAppearance '{surfaceAppearance:GetFullName()}'.`
				)
			end
			call:fail(
				ErrorSourceStrings.Keys.TexturePack_DownloadFailed,
				{
					SurfaceAppearanceName = surfaceAppearance:GetFullName(),
				},
				surfaceAppearance
			)
		elseif not result then
			call:fail(
				ErrorSourceStrings.Keys.TexturePack_Mismatch,
				{
					SurfaceAppearanceName = surfaceAppearance:GetFullName(),
				},
				surfaceAppearance
			)
		end
	end
end

return TexturePackConsistent