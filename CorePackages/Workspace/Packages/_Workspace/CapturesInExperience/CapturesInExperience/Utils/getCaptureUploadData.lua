local Package = script.Parent.Parent
local CaptureService = game:GetService("CaptureService")

local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local function getCaptureUploadData(p)
	if FFlagUseRbxstorageInGallery and p.type == CaptureType.Video then
		return nil
	end

	local success, result = pcall(function()
		return CaptureService:GetCaptureUploadDataAsync(p.filePath)
	end)

	if not success then
		return nil
	end

	return result
end

return getCaptureUploadData