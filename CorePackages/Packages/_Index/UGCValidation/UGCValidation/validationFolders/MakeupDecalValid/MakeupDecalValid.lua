local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local ConstantsInterface = require(Package.ConstantsInterface)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local createEditableInstancesForContext = require(Package.util.createEditableInstancesForContext)

local getFFlagUGCValidateDecalTextureLimits = require(Package.flags.getFFlagUGCValidateDecalTextureLimits)
local getFFlagUGCValidationAllowFullVaas = require(Package.flags.getFFlagUGCValidationAllowFullVaas)

local defineFastInt = game:DefineFastInt("ValidateMakeupZoneIncludeToleranceHundredthsPercent", 100)

local defineFastInt2 = game:DefineFastInt("ValidateMakeupZoneExcludeHundredthsPercent", 200)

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

local MakeupDecalValid = {
	categories = { ValidationEnums.UploadCategory.MAKEUP },

	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.consumerConfig,
		ValidationEnums.SharedDataMember.uploadEnum,
	},

	expectedFailures = {},
}

local function validateTextureSize(call, instance, fullName: string, fieldName: string, maxSize: number, flag: boolean)
	local success, result = pcall(function()
		return UGCValidationService:GetEditableImageSize(instance)
	end)

	if not success then
		if flag then
			call:forceError(
				string.format(
					"Failed to load texture data for '%s'. Make sure the texture exists and try again.",
					fullName
				)
			)
		end
		call:fail(ErrorSourceStrings.Keys.MakeupDecal_FailedToLoadTextureData, {
			fullName = fullName,
		})
		return
	end

	if maxSize < result.X or maxSize < result.Y then
		call:fail(ErrorSourceStrings.Keys.MakeupDecal_TextureTooBig, {
			sizeX = tostring(result.X),
			sizeY = tostring(result.Y),
			fullName = fullName,
			maxSize = tostring(maxSize),
			fieldName = fieldName,
		})
	end
end

local function validateCoverageOutsideIncludeBounds(
	call,
	rootInstance,
	object,
	vector: Vector2,
	vector_2: Vector2,
	item,
	assetTypeName: string
)
	local v = (vector_2.X - vector.X) * (vector_2.Y - vector.Y) * defineFastInt / 10000 * 255

	local sum = 0

	local pixelsBuffer = object:ReadPixelsBuffer(Vector2.new(0, 0), object.Size)
	local count = 0
	local y = object.Size.Y - 1
	for i = 0, buffer.len(pixelsBuffer) - 1, 4 do
		if count == object.Size.X then
			count = 0
			y -= 1
		end

		local byte = buffer.readu8(pixelsBuffer, i + 3)
		if byte > 0 and (count < vector.X or y < vector.Y or count > vector_2.X or y > vector_2.Y) then
			sum += byte
		end

		count += 1
	end

	if sum > v then
		call:fail(ErrorSourceStrings.Keys.MakeupDecal_UVZoneIncludeViolation, {
			instanceName = rootInstance.Name,
			minBound = tostring(item.MinBound),
			maxBound = tostring(item.MaxBound),
			assetTypeName = assetTypeName,
		})
	end
end

local function validateCoverageInsideExcludeBounds(
	call,
	rootInstance,
	object,
	vector: Vector2,
	vector_2: Vector2,
	item,
	assetTypeName: string
)
	local v = (vector_2.X - vector.X) * (vector_2.Y - vector.Y) * defineFastInt2 / 10000 * 255

	local sum = 0

	local pixelsBuffer = object:ReadPixelsBuffer(Vector2.new(0, 0), object.Size)
	local count = 0
	local y = object.Size.Y - 1
	for i = 0, buffer.len(pixelsBuffer) - 1, 4 do
		if count == object.Size.X then
			count = 0
			y -= 1
		end

		local byte = buffer.readu8(pixelsBuffer, i + 3)
		if byte > 0 and count > vector.X and y > vector.Y and count < vector_2.X and y < vector_2.Y then
			sum += byte
		end

		count += 1
	end

	if sum > v then
		call:fail(ErrorSourceStrings.Keys.MakeupDecal_UVZoneExcludeViolation, {
			instanceName = rootInstance.Name,
			minBound = tostring(item.MinBound),
			maxBound = tostring(item.MaxBound),
			assetTypeName = assetTypeName,
		})
	end
end

local function validateUVZones(object, rootInstance, foundInstance, wrapTextureTransfer, assetUVBound, name: string)
	local boundDifference = wrapTextureTransfer.UVMaxBound - wrapTextureTransfer.UVMinBound

	for _, item in assetUVBound do
		local ratio = (item.MinBound - wrapTextureTransfer.UVMinBound) / boundDifference
		local ratio2 = (item.MaxBound - wrapTextureTransfer.UVMinBound) / boundDifference

		local vector = ratio * foundInstance.Size
		local vector_2 = ratio2 * foundInstance.Size

		if item.isIncludeBound then
			validateCoverageOutsideIncludeBounds(
				object,
				rootInstance,
				foundInstance,
				vector,
				vector_2,
				item,
				name
			)
		else
			validateCoverageInsideExcludeBounds(
				object,
				rootInstance,
				foundInstance,
				vector,
				vector_2,
				item,
				name
			)
		end
	end
end

function MakeupDecalValid.run(call, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType
	local consumerConfig = data.consumerConfig

	local v
	if getFFlagUGCValidationAllowFullVaas() and consumerConfig.isVaaS then
		v = consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend
	else
		v = sourceSet[consumerConfig.source] == true
	end

	local wrapTextureTransfer = rootInstance:FindFirstChildOfClass("WrapTextureTransfer")
	if wrapTextureTransfer == nil then
		error(string.format("WrapTextureTransfer child not found for %s", rootInstance.Name))
	end

	call:setReportingInstance(rootInstance)

	local preloadedEditableImages = data.consumerConfig.preloadedEditableImages

	local flag = sourceSet2[consumerConfig.source] == true

	local decal = Constants.TEXTURE_CONTENT_ID_FIELDS.Decal
	if not decal then
		error("No texture content ID fields defined for Decal class")
	end

	local foundInstance

	for _, fieldName in decal do
		local entry = rootInstance[fieldName .. "Content"]
		if not (entry and entry.Uri ~= nil and entry.Uri ~= "" or flag and entry and entry.Object) then
			continue
		end

		local editableInstanceInfo, v2 = createEditableInstancesForContext.getEditableInstanceInfo(
			entry,
			preloadedEditableImages,
			"EditableImage",
			flag
		)

		if editableInstanceInfo and v2 and v2.instance then
			local instance = v2.instance

			if fieldName == "ColorMap" then
				foundInstance = instance
			end

			local v3 = Constants.MAX_TEXTURE_SIZE
			if getFFlagUGCValidateDecalTextureLimits() and assetType then
				v3 = ConstantsInterface.getTextureLimit(assetType, rootInstance, fieldName)
			end

			validateTextureSize(call, instance, rootInstance:GetFullName() .. "." .. fieldName, fieldName, v3, v)
		else
			if v then
				call:forceError(string.format("Failed to load %s for Decal %s", fieldName, rootInstance.Name))
			end
			call:fail(ErrorSourceStrings.Keys.MakeupDecal_FailedToLoadTexture, {
				fieldName = fieldName,
				instanceName = rootInstance.Name,
			})
		end
	end

	if not foundInstance then
		call:fail(ErrorSourceStrings.Keys.MakeupDecal_NoColorMap, {
			instanceName = rootInstance.Name,
		})
		return
	end

	local assetUVBound = Constants.MAKEUP_INFO.AssetUVBounds[assetType]
	if assetUVBound then
		validateUVZones(
			call,
			rootInstance,
			foundInstance,
			wrapTextureTransfer,
			assetUVBound,
			assetType.Name
		)
	end
end

return MakeupDecalValid