local UserLib = script:FindFirstAncestor("UserLib")

local Constants = require(UserLib.Utils.Constants)

local ThumbnailRequest = {}

function ThumbnailRequest.new()
	local v = {}

	v.thumbnailType = Constants.RbxAvatarThumbnailTypesFromEnum.HeadShot
	v.thumbnailSize = Constants.RbxThumbnailSizes.Size150x150
	return v
end

function ThumbnailRequest.fromData(thumbnailType, thumbnailSize)
	local thumbnailRequest = ThumbnailRequest.new()
	thumbnailRequest.thumbnailType = thumbnailType
	thumbnailRequest.thumbnailSize = thumbnailSize
	return thumbnailRequest
end

return ThumbnailRequest