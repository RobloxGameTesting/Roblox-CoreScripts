local Package = script.Parent.Parent

local CaptureService = require(Package.Services.CaptureService)
local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local captureServiceGetScreenshotCaptureObject = game:GetEngineFeature("CaptureServiceGetScreenshotCaptureObject")

local function getCaptureObject(data)
	if data.CaptureType ~= nil then
		return data
	end

	if data.type == CaptureType.Video then
		return data.videoCapture
	end

	if data.capture ~= nil then
		return data.capture
	elseif captureServiceGetScreenshotCaptureObject then
		return (CaptureService:GetScreenshotCaptureObject(data.filePath))
	end
	return nil
end

return getCaptureObject