local CaptureService = game:GetService("CaptureService")

local function isImageAttachmentSupported()
	local success, result = pcall(function()
		return game:GetEngineFeature("CaptureServiceStartUploadCoreScriptBypass")
			and CaptureService.ReadCapturesFromGalleryAsync ~= nil
			and CaptureService.StartUploadCaptureAsync ~= nil
			and CaptureService.CheckUploadCaptureStatusAsync ~= nil
	end)
	return success and result == true
end

return isImageAttachmentSupported