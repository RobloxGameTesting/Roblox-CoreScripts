local parent = script.Parent.Parent
local parent2 = parent.Parent
local THUMBNAILS_URL = require(parent2.Http).Url.THUMBNAILS_URL

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("GetThumbnailByAssetId", function(callback, data)
		return callback(THUMBNAILS_URL):path("v1"):path("batch"):body({
			{
				targetId = data.assetId,
				type = data.assetType,
				size = data.size,
			},
		})
	end)
end