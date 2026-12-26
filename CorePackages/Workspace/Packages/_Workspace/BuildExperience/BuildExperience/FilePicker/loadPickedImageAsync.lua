local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FIntBuildChatPhotoMaxFileBytes = require(BuildExperience.Flags.FIntBuildChatPhotoMaxFileBytes)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local compressImageAsync = require(script.Parent.compressImageAsync)
local getPhotoAttachmentFlow = require(script.Parent.getPhotoAttachmentFlow)

local dict = {
	Uncompressed = {
		["image/png"] = true,
		["image/jpeg"] = true,
	},
	Compressed = {
		["image/png"] = true,
		["image/jpeg"] = true,
		["image/webp"] = true,
	},
}

local function loadPickedImageAsync(object, key, callback)
	local success, result = pcall(function()
		return object:LoadAsync({ MaxSizeBytes = FIntBuildChatPhotoMaxFileBytes })
	end)
	if not success then
		return { status = "LoadFailed" }
	end
	local file = result.File
	if result.Status ~= "Success" or file == nil then
		return { status = result.Status == "TooLarge" and "TooLarge" or "LoadFailed" }
	end

	local v = if FFlagBuildChatAttachmentTelemetry then { sizeBytes = file:GetSizeBytes() } else nil

	local mimeType = file:GetMimeType()
	if not dict[key][mimeType] then
		file:Destroy()
		if FFlagBuildChatAttachmentTelemetry then
			return { status = "NotSupported" }, v
		end
		return { status = "NotSupported" }
	end
	if key == "Compressed" then
		if FFlagBuildChatAttachmentTelemetry and v ~= nil then
			if callback ~= nil then
				callback()
			end
			local startTime = os.clock()
			local compressedImage, encoding = compressImageAsync(file)
			v.compressSeconds = os.clock() - startTime
			v.encoding = encoding
			file:Destroy()
			return compressedImage, v
		end
		local compressedImage = compressImageAsync(file)
		file:Destroy()
		return compressedImage
	end

	local success2, result2 = pcall(function()
		return file:CreateDataModelContentAsync()
	end)
	file:Destroy()
	if not success2 then
		if FFlagBuildChatAttachmentTelemetry then
			return { status = "LoadFailed" }, v
		end
		return { status = "LoadFailed" }
	end

	if FFlagBuildChatAttachmentTelemetry then
		return { status = "Success", content = result2, mimeType = mimeType, aspectRatio = nil }, v
	end
	return { status = "Success", content = result2, mimeType = mimeType, aspectRatio = nil }
end

return loadPickedImageAsync