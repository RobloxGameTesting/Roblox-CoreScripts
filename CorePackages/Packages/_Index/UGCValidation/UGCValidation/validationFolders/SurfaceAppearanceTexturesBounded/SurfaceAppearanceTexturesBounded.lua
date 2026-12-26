local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local ConstantsInterface = require(Package.ConstantsInterface)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local FetchAllDesiredData = require(Package.validationSystem.dataFetchModules.FetchAllDesiredData)

local defineFastInts = {
	ColorMap = game:DefineFastInt("AccessoryColorMapMaxSize", 1024),

	MetalnessMap = game:DefineFastInt("AccessoryMetalnessMapMaxSize", 256),

	NormalMap = game:DefineFastInt("AccessoryNormalMapMaxSize", 256),

	RoughnessMap = game:DefineFastInt("AccessoryRoughnessMapMaxSize", 256),
}

local SurfaceAppearanceTexturesBounded = {}

SurfaceAppearanceTexturesBounded.categories = {
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}

SurfaceAppearanceTexturesBounded.requiredData = {}
SurfaceAppearanceTexturesBounded.conditionalData = { ValidationEnums.SharedDataMember.meshTextures }

SurfaceAppearanceTexturesBounded.expectedFailures = {}

function SurfaceAppearanceTexturesBounded.run(call, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType
	local meshTextures = data.meshTextures
	local consumerConfig = data.consumerConfig

	if not meshTextures or meshTextures == FetchAllDesiredData.DATA_FETCH_FAILURE then
		call:fetchError("Failed to load texture data for surface appearance texture bounds check")
		return
	end

	local isBackend = consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, part in descendants do
		if not part:IsA("MeshPart") then
			continue
		end

		local surfaceAppearance = part:FindFirstChildWhichIsA("SurfaceAppearance")
		if not surfaceAppearance then
			continue
		end

		local meshTexture = meshTextures[part.Name]
		if not meshTexture or not meshTexture.isPBR then
			continue
		end

		local fieldNames = { "ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap", "EmissiveMask" }
		for _, fieldName in fieldNames do
			local entry = meshTexture[fieldName]
			if not entry or not entry.editable then
				continue
			end

			local maxSize
			if assetType then
				maxSize = ConstantsInterface.getTextureLimit(assetType, surfaceAppearance, fieldName)
			else
				maxSize = defineFastInts[fieldName]
			end

			local success, result = pcall(function()
				return UGCValidationService:GetEditableImageSize(entry.editable)
			end)

			if not success then
				if isBackend then
					call:fetchError(
						string.format(
							"Failed to get texture size for '%s'. Make sure the texture exists and try again.",
							surfaceAppearance:GetFullName() .. "." .. fieldName
						)
					)
				end
				call:fail(ErrorSourceStrings.Keys.TextureSize_FailedToLoad, {
					FullName = surfaceAppearance:GetFullName() .. "." .. fieldName,
				}, surfaceAppearance)
			elseif maxSize < result.X or maxSize < result.Y then
				call:fail(ErrorSourceStrings.Keys.TextureSize_TooBig, {
					Width = tostring(result.X),
					Height = tostring(result.Y),
					FullName = surfaceAppearance:GetFullName() .. "." .. fieldName,
					MaxSize = tostring(maxSize),
					FieldName = fieldName,
				}, surfaceAppearance)
			end
		end
	end
end

return SurfaceAppearanceTexturesBounded