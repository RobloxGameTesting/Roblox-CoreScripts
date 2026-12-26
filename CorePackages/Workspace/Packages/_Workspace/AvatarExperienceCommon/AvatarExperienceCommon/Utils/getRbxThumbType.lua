local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants

local function getRbxThumbType(kind: string)
	if kind == "Bundle" then
		return Constants.RbxthumbTypes.BundleThumbnail
	elseif kind == "Asset" then
		return Constants.RbxthumbTypes.Asset
	end
	return nil
end

return getRbxThumbType