local Package = script.Parent.Parent

local CaptureService = game:GetService("CaptureService")

local CaptureType = require(Package.Enums.CaptureType)
local RetrieveCaptures = require(Package.Thunks.RetrieveCaptures)

local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

return function(list)
	local list2 = {}
	for _, item in ipairs(list) do
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			table.insert(list2, item)
		elseif FFlagUseRbxstorageInGallery and item.type == CaptureType.Video then
			table.insert(list2, item.videoCapture)
		elseif item.type == CaptureType.Screenshot then
			table.insert(list2, item.filePath)
		end
	end

	return function(object)
		CaptureService:DeleteCapturesAsync(list2)
		object:dispatch(RetrieveCaptures())
	end
end