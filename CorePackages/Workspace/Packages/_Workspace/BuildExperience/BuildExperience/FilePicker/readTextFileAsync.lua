local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FIntBuildChatTextAttachmentMaxUtf16CodeUnits = require(BuildExperience.Flags.FIntBuildChatTextAttachmentMaxUtf16CodeUnits)
local FIntBuildChatTextFileLoadMaxBytes = require(BuildExperience.Flags.FIntBuildChatTextFileLoadMaxBytes)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local getUtf16Length = require(BuildExperience.utils.getUtf16Length)

local statuses = {
	TooLarge = "TooLarge",
	Unavailable = "Unavailable",
	InsufficientStorage = "InsufficientStorage",
	PlatformError = "PlatformError",
	Cancelled = "Cancelled",
}

local function getMaxTextSizeBytes() -- 2 equivalent calls inferred from this helper
	return 3 * FIntBuildChatTextAttachmentMaxUtf16CodeUnits + 3
end

local function readLoadedTextFileAsync(file)
	local v = { sizeBytes = file:GetSizeBytes() }
	if v.sizeBytes == 0 then
		file:Destroy()
		return { status = "Empty" }, v
	end
	if v.sizeBytes > getMaxTextSizeBytes() then -- inferred equivalent call
		file:Destroy()
		return { status = "TooLarge" }, v
	end
	local success, result = pcall(function()
		return file:ReadBytesAsync(0, v.sizeBytes)
	end)
	file:Destroy()
	if not success or result == nil then
		return { status = "ReadFailed" }, v
	end
	local text = buffer.tostring(result)
	if string.sub(text, 1, 3) == "\239\187\191" then
		text = string.sub(text, 4)
	end
	if text == "" then
		return { status = "Empty" }, v
	end
	if utf8.len(text) == nil or string.find(text, "\0", 1, true) ~= nil then
		return { status = "NotText" }, v
	end
	local utf16Length = getUtf16Length(text)
	v.sizeUtf16 = utf16Length
	if utf16Length > FIntBuildChatTextAttachmentMaxUtf16CodeUnits then
		return { status = "TooLarge" }, v
	end
	return { status = "Success", text = text }, v
end

local function readTextFileAsync(object)
	local maxSizeBytes
	if FFlagBuildChatAttachmentTelemetry then
		maxSizeBytes = math.max(FIntBuildChatTextFileLoadMaxBytes, getMaxTextSizeBytes()) -- inferred equivalent call
	else
		maxSizeBytes = 3 * FIntBuildChatTextAttachmentMaxUtf16CodeUnits + 3
	end
	local async = object:LoadAsync({ MaxSizeBytes = maxSizeBytes })
	local file = async.File
	if async.Status ~= "Success" or file == nil then
		return { status = statuses[async.Status] or "PlatformError" }
	end

	if FFlagBuildChatAttachmentTelemetry then
		return readLoadedTextFileAsync(file)
	end
	local sizeBytes = file:GetSizeBytes()
	if sizeBytes == 0 then
		file:Destroy()
		return { status = "Empty" }
	end
	local success, result = pcall(function()
		return file:ReadBytesAsync(0, sizeBytes)
	end)
	file:Destroy()
	if not success or result == nil then
		return { status = "ReadFailed" }
	end
	local text = buffer.tostring(result)
	if string.sub(text, 1, 3) == "\239\187\191" then
		text = string.sub(text, 4)
	end
	if text == "" then
		return { status = "Empty" }
	end
	if utf8.len(text) == nil or string.find(text, "\0", 1, true) ~= nil then
		return { status = "NotText" }
	end
	if getUtf16Length(text) > FIntBuildChatTextAttachmentMaxUtf16CodeUnits then
		return { status = "TooLarge" }
	end
	return { status = "Success", text = text }
end

return readTextFileAsync