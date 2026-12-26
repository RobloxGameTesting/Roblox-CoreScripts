local Package = script.Parent.Parent

local CaptureService = require(Package.Services.CaptureService)

local CaptureType = require(Package.Enums.CaptureType)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local ToastTriggered = require(Package.Actions.ToastTriggered)

local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

return function(captureInfo)
	return function(object)
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			CaptureService:SaveCapturesToExternalStorageAsync({ captureInfo })
		elseif FFlagUseRbxstorageInGallery and captureInfo.type == CaptureType.Video then
			CaptureService:SaveVideoCaptureToExternalStorage(captureInfo.videoCapture)
		else
			CaptureService:SaveCaptureToExternalStorage(captureInfo.filePath)
		end

		object:dispatch(ToastTriggered(CapturesToastType.CaptureSavedToDevice, {
			captureInfo = captureInfo,
		}))
	end
end