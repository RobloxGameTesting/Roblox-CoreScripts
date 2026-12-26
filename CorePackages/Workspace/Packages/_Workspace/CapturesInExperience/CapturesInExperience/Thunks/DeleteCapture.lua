local Package = script.Parent.Parent

local CaptureService = game:GetService("CaptureService")

local RetrieveCaptures = require(Package.Thunks.RetrieveCaptures)

local CaptureType = require(Package.Enums.CaptureType)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)
local FFlagCapturesVideoDeleteAsync = require(Package.Flags.FFlagCapturesVideoDeleteAsync)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

return function(data)
	return function(object)
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			local list = { data }
			CaptureService:DeleteCapturesAsync(list)
		elseif FFlagUseRbxstorageInGallery and data.type == CaptureType.Video then
			if FFlagCapturesVideoDeleteAsync then
				CaptureService:DeleteVideoCaptureAsync(data.videoCapture)
			else
				CaptureService:DeleteVideoCapture(data.videoCapture)
			end
		else
			CaptureService:DeleteCapture(data.filePath)
		end
		object:dispatch(RetrieveCaptures())
	end
end