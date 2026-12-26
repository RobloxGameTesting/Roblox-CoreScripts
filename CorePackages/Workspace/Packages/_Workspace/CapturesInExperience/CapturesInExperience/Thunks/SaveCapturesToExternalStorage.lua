local Package = script.Parent.Parent

local CaptureService = require(Package.Services.CaptureService)

local CaptureType = require(Package.Enums.CaptureType)
local CapturesToastType = require(Package.Enums.CapturesToastType)
local ToastTriggered = require(Package.Actions.ToastTriggered)

local Types = require(Package.Types)

local FFlagCapturesVideoBulkManagerStopGap = require(Package.Flags.FFlagCapturesVideoBulkManagerStopGap)
local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local FFlagCapturesInExpMomentsToastDownloadButton = require(Package.Flags.FFlagCapturesInExpMomentsToastDownloadButton)

return function(list)
	local list2 = {}
	for _, item in ipairs(list) do
		if
			FFlagCapturesInExpMomentsToastDownloadButton
			and not FFlagEnableCapturesGalleryRetrievalCoreScript
			and typeof(item) ~= "table"
		then
			table.insert(list2, item)
		elseif FFlagEnableCapturesGalleryRetrievalCoreScript then
			if FFlagCapturesVideoBulkManagerStopGap then
				local preCaptureShared = CaptureService:PreCaptureShared(item)
				table.insert(list2, preCaptureShared)
			else
				table.insert(list2, item)
			end
		elseif FFlagUseRbxstorageInGallery and item.type == CaptureType.Video then
			local preVideoCaptureShared = CaptureService:PreVideoCaptureShared(item.videoCapture)
			table.insert(list2, preVideoCaptureShared)
		elseif item.type == CaptureType.Screenshot then
			table.insert(list2, item.filePath)
		end
	end

	return function(object)
		CaptureService:SaveCapturesToExternalStorageAsync(list2)
		object:dispatch(ToastTriggered(CapturesToastType.CaptureSavedToDevice, {
			captureInfo = list[1],
		}))
	end
end