local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Assets, preloadAsset = FoundationCloudAssets.Assets, FoundationCloudAssets.preloadAsset
local result = require(AppChat.Logger):new("loadFoundationCloudAsset")

local function loadFoundationCloudAsset(key: string)
	preloadAsset(key)
	local asset = Assets[key]
	if not asset then
		result:error("FoundationCloudAsset not found: %s", key)
		return "", { X = 0, Y = 0 }
	end
	return asset.assetId, asset.size
end

return loadFoundationCloudAsset