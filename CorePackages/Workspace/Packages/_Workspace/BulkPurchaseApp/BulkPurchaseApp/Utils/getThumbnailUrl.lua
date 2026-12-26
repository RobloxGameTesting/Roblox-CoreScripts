local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local UserLib = require(parent.UserLib)
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local Constants = UserLib.Utils.Constants

local function getRbxThumbType(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "AvatarBundle" then
		return Constants.RbxthumbTypes.BundleThumbnail
	end
	return Constants.RbxthumbTypes.Asset
end

local function getThumbnailUrl(p: string, p2: string)
	return getRbxthumbWithTypeSizeAndOptions(p, getRbxThumbType(p2), 150) -- inferred equivalent call
end

return getThumbnailUrl