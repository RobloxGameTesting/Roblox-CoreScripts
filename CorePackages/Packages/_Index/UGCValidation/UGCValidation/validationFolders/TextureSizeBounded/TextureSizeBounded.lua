local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local ConstantsInterface = require(Package.ConstantsInterface)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local FetchAllDesiredData = require(Package.validationSystem.dataFetchModules.FetchAllDesiredData)

local TextureSizeBounded = {}

TextureSizeBounded.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}

TextureSizeBounded.requiredData = {}
TextureSizeBounded.conditionalData = { ValidationEnums.SharedDataMember.meshTextures }

TextureSizeBounded.expectedFailures = {}

local function checkEditableImageSize(
	editable,
	maxSize: number,
	fullName: string,
	fieldName: string,
	call,
	p,
	consumerConfig
)
	local success, result = pcall(function()
		return UGCValidationService:GetEditableImageSize(editable)
	end)

	if not success then
		if consumerConfig and consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend then
			call:fetchError(
				string.format(
					"Failed to get texture size for '%s'. Make sure the texture exists and try again.",
					fullName
				)
			)
		end
		call:fail(ErrorSourceStrings.Keys.TextureSize_FailedToLoad, { FullName = fullName }, p)
		return
	end

	if maxSize < result.X or maxSize < result.Y then
		call:fail(ErrorSourceStrings.Keys.TextureSize_TooBig, {
			Width = tostring(result.X),
			Height = tostring(result.Y),
			FullName = fullName,
			MaxSize = tostring(maxSize),
			FieldName = fieldName,
		}, p)
	end
end

function TextureSizeBounded.run(object, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType
	local meshTextures = data.meshTextures
	local consumerConfig = data.consumerConfig
	local uploadCategory = data.uploadCategory

	if not meshTextures or meshTextures == FetchAllDesiredData.DATA_FETCH_FAILURE then
		object:fetchError("Failed to load texture data for texture size check")
		return
	end

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, part in descendants do
		local part2
		local name = ""

		if part:IsA("MeshPart") then
			part2 = part
			name = part.Name
		elseif part:IsA("Part") then
			local specialMesh = part:FindFirstChildOfClass("SpecialMesh")
			if specialMesh then
				part2 = specialMesh
				name = part.Name
			end
		end

		if not part2 then
			continue
		end

		local meshTexture = meshTextures[name]
		if not meshTexture then
			continue
		end

		local flag = uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
			or uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD
		if meshTexture.isPBR and flag then
			local surfaceAppearance = part2:FindFirstChildWhichIsA("SurfaceAppearance")
			if surfaceAppearance then
				local fieldNames = { "ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap", "EmissiveMask" }
				for _, fieldName in fieldNames do
					local entry = meshTexture[fieldName]
					if entry and entry.editable then
						local textureLimit = ConstantsInterface.getTextureLimit(assetType, surfaceAppearance, fieldName)
						checkEditableImageSize(
							entry.editable,
							textureLimit,
							surfaceAppearance:GetFullName() .. "." .. fieldName,
							fieldName,
							object,
							surfaceAppearance,
							consumerConfig
						)
					end
				end
			end
		elseif not meshTexture.isPBR and meshTexture.Texture and meshTexture.Texture.editable then
			local fieldName = part2:IsA("MeshPart") and "TextureID" or "TextureId"

			local textureLimit = ConstantsInterface.getTextureLimit(assetType, part2, fieldName)
			checkEditableImageSize(
				meshTexture.Texture.editable,
				textureLimit,
				part2:GetFullName(),
				fieldName,
				object,
				part2,
				consumerConfig
			)
		end
	end
end

return TextureSizeBounded