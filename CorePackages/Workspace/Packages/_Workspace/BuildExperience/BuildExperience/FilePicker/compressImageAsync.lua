local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatPhotoCompressQualityFlags = require(BuildExperience.Flags.FFlagBuildChatPhotoCompressQualityFlags)
local FIntBuildChatPhotoCompressMaxBytes = require(BuildExperience.Flags.FIntBuildChatPhotoCompressMaxBytes)
local FIntBuildChatPhotoCompressMaxDimension = require(BuildExperience.Flags.FIntBuildChatPhotoCompressMaxDimension)
local FIntBuildChatPhotoCompressMinDimension = require(BuildExperience.Flags.FIntBuildChatPhotoCompressMinDimension)

local FStringBuildChatPhotoCompressQualitySteps = require(BuildExperience.Flags.FStringBuildChatPhotoCompressQualitySteps)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local getLoadedFileService = require(script.Parent.getLoadedFileService)
local parseCompressQualitySteps = require(script.Parent.parseCompressQualitySteps)

local qualitySteps
if FFlagBuildChatPhotoCompressQualityFlags then
	qualitySteps = parseCompressQualitySteps(FStringBuildChatPhotoCompressQualitySteps) or { 85, 78, 70, 62, 55 }
else
	qualitySteps = { 85, 78, 70, 62, 55 }
end

local FIntBuildChatPhotoCompressMinDimension2
if FFlagBuildChatPhotoCompressQualityFlags then
	FIntBuildChatPhotoCompressMinDimension2 =
		if FIntBuildChatPhotoCompressMinDimension >= 1 then FIntBuildChatPhotoCompressMinDimension else 480
else
	FIntBuildChatPhotoCompressMinDimension2 = 480
end

local v = {
	Encoding = "JPEG",
	MaxDimension = math.max(FIntBuildChatPhotoCompressMinDimension2, FIntBuildChatPhotoCompressMaxDimension),
	SizeLimit = {
		MaxBytes = math.max(1, FIntBuildChatPhotoCompressMaxBytes),
		QualitySteps = qualitySteps,
		MinDimension = FIntBuildChatPhotoCompressMinDimension2,
	},
}

local v2 = {
	Encoding = "JPEG",
	Quality = qualitySteps[#qualitySteps],
	MaxDimension = FIntBuildChatPhotoCompressMinDimension2,
}

local function compressImageAsync(p)
	local loadedFileService = getLoadedFileService()
	if loadedFileService == nil then
		return { status = "LoadFailed" }
	end
	local function compressAsync(p2) -- 2 equivalent calls inferred from this helper
		local success, result = pcall(function()
			return loadedFileService:CompressImageAsync(p, p2)
		end)
		return if success then result else nil
	end

	local result = compressAsync(v) -- inferred equivalent call
	local v3 = if FFlagBuildChatAttachmentTelemetry then nil else nil
	local isBudgetUnreachable = if FFlagBuildChatAttachmentTelemetry then false else nil

	if result ~= nil and result.Status == "SizeLimitUnreachable" then
		if FFlagBuildChatAttachmentTelemetry then
			v3 = result.EncodeAttempts
			isBudgetUnreachable = true
		end
		result = compressAsync(v2) -- inferred equivalent call
		if result == nil or result.Status ~= "Success" then
			if FFlagBuildChatAttachmentTelemetry then
				return { status = "LoadFailed" }, {
					attempts = if v3 ~= nil then v3 + 1 else nil,
					isBudgetUnreachable = true,
				}
			end
			return { status = "LoadFailed" }
		end
	end

	if result == nil then
		return { status = "LoadFailed" }
	end
	local content = result.Content
	local mimeType = result.MimeType
	if result.Status == "UnsupportedFormat" then
		return { status = "NotSupported" }
	elseif result.Status == "TooLarge" then
		return { status = "TooLarge" }
	elseif result.Status ~= "Success" or content == nil or mimeType == nil then
		return { status = "LoadFailed" }
	end
	local resolution = result.Resolution
	local v4 = {
		status = "Success",
		content = content,
		mimeType = mimeType,
		aspectRatio = if resolution ~= nil and resolution.Y > 0 then resolution.X / resolution.Y else nil,
	}
	if FFlagBuildChatAttachmentTelemetry then
		return v4, {
			mimeType = mimeType,
			sizeBytes = result.SizeBytes,
			resolution = resolution,
			quality = if isBudgetUnreachable then v2.Quality else result.Quality,
			attempts = if not isBudgetUnreachable then result.EncodeAttempts elseif v3 ~= nil then v3 + 1 else nil,

			isBudgetUnreachable = isBudgetUnreachable,
		}
	end
	return v4, nil
end

return compressImageAsync