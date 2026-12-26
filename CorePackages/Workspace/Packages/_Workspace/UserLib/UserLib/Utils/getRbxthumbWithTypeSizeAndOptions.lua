local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local Constants = require(script.Parent.Constants)
local SharedFlags = require(parent.SharedFlags)

local thumbnails = {
	[Constants.RbxthumbTypes.Avatar] = SharedFlags.FFlagAXBackgroundsInAvatarThumbnails,
	[Constants.RbxthumbTypes.AvatarBust] = SharedFlags.FFlagAXBackgroundsInAvatarBustThumbnails,
	[Constants.RbxthumbTypes.AvatarHeadShot] = SharedFlags.FFlagAXBackgroundsInHeadshotThumbnails,
	[Constants.RbxthumbTypes.Outfit] = SharedFlags.FFlagAXBackgroundsInOutfitThumbnails,
}

local function getRbxthumbWithTypeSizeAndOptions(
	p: string,
	key,
	p2: number,
	flag: boolean?,
	flag2: boolean?,
	flag3: boolean?
)
	local text = string.format("rbxthumb://type=%s&id=%s&w=%d&h=%d", key, tostring(p), p2, p2)
	if flag then
		text ..= "&filters=circular"
	end
	if flag2 then
		text ..= "&timestamp=" .. os.time()
	end
	if thumbnails[key] then
		text ..= "&includeBackground=true"
	end
	if flag3 and key == Constants.RbxthumbTypes.AvatarHeadShot then
		text ..= "&includeprofileframe=true"
	end
	return text
end

return getRbxthumbWithTypeSizeAndOptions