local SocialUtil = {}

local CorePackages = game:GetService("CorePackages")

local getRbxthumbWithTypeSizeAndOptions = require(CorePackages.Workspace.Packages.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions
local constants = require(CorePackages.Workspace.Packages.UserLib).Utils.Constants

local Size100x100 = Enum.ThumbnailSize.Size100x100
local AvatarThumbnail = Enum.ThumbnailType.AvatarThumbnail

function SocialUtil.GetPlayerImage(player, thumbnailSize, thumbnailType, _)
	thumbnailSize = thumbnailSize or Size100x100
	thumbnailType = thumbnailType or AvatarThumbnail

	local v = 0

	if thumbnailType == Enum.ThumbnailType.HeadShot or thumbnailType == Enum.ThumbnailType.AvatarBust then
		local v2
		if thumbnailSize == Enum.ThumbnailSize.Size48x48 then
			v2 = 48
		elseif thumbnailSize == Enum.ThumbnailSize.Size60x60 then
			v2 = 60
		else
			v2 = 150
		end

		return getRbxthumbWithTypeSizeAndOptions(player, constants.RbxthumbTypes.AvatarHeadShot, v2)
	end
	if thumbnailType == Enum.ThumbnailType.AvatarThumbnail then
		if
			thumbnailSize == Enum.ThumbnailSize.Size48x48
			or thumbnailSize == Enum.ThumbnailSize.Size60x60
			or thumbnailSize == Enum.ThumbnailSize.Size100x100
		then
			v = 100
		elseif
			thumbnailSize == Enum.ThumbnailSize.Size150x150
			or thumbnailSize == Enum.ThumbnailSize.Size180x180
			or thumbnailSize == Enum.ThumbnailSize.Size352x352
		then
			v = 352
		elseif thumbnailSize == Enum.ThumbnailSize.Size420x420 then
			v = 720
		end
		return getRbxthumbWithTypeSizeAndOptions(player, constants.RbxthumbTypes.Avatar, v)
	end

	return "ThumbnailErrorForSocialUtil.GetPlayerImage"
end

return SocialUtil