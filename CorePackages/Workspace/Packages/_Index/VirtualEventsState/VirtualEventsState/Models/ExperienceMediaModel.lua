local ExperienceMediaModel = {}

function ExperienceMediaModel.mock(imageId: number?)
	return {
		assetTypeId = -1,
		assetType = "Image",
		imageId = imageId or 123456789,
		videoHash = nil,
		videoTitle = nil,
		approved = true,
		altText = "Alt Text",
	}
end

return ExperienceMediaModel