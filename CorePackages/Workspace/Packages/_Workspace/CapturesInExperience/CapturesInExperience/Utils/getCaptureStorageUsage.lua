local CaptureService = game:GetService("CaptureService")

local Package = script.Parent.Parent

local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

function formatBytes(result: number): string
	local list = { "Bytes", "KB", "MB", "GB", "TB" }

	local exponent = math.floor(math.log(result) / 6.931471805599453)
	local v = result / math.pow(1024, exponent)
	local formatString = "%.2f%s"
	if exponent <= 2 then
		v = math.round(v)
		formatString = "%d%s"
	end

	if not list[exponent + 1] then
		return ""
	end

	return string.format(formatString, v, list[exponent + 1])
end

local function getCaptureStorageUsage(list)
	if #list == 0 then
		return
	end

	local filePaths = {}
	if not FFlagEnableCapturesGalleryRetrievalCoreScript then
		for _, item in ipairs(list) do
			if not FFlagUseRbxstorageInGallery or item.type ~= CaptureType.Video then
				table.insert(filePaths, item.filePath)
			end
		end
	end

	local _, result = pcall(function()
		return CaptureService:GetCaptureStorageSizeAsync(filePaths)
	end)

	return formatBytes(result)
end

return getCaptureStorageUsage