local parent = script.Parent
local ContentProvider = game:GetService("ContentProvider")
local ItemType = require(parent.Enums.ItemType)

local text = string.gsub(ContentProvider.BaseUrl:lower(), "https?://m.", "https?://www.")
local text2 = text .. "thumbs/asset.ashx?assetid="
local formatString = text .. "outfit-thumbnail/image?userOutfitId=%s&width=100&height=100&format=png"

local function getPreviewImageUrl(data, platform)
	local id

	if data.itemType == ItemType.Bundle then
		if data.costumeId then
			return string.format(formatString, data.costumeId)
		end

		id = data.items[1].id
	elseif data.AssetId ~= nil and data.AssetId ~= 0 then
		id = data.AssetId
	elseif data.IconImageAssetId ~= nil then
		id = data.IconImageAssetId
	elseif data.ImageUrl ~= nil then
		return data.ImageUrl
	elseif platform == Enum.Platform.XBoxOne then
		return "rbxasset://textures/ui/Shell/Icons/ROBUXIcon@1080.png"
	end

	return text2 .. tostring(id) .. "&x=100&y=100&format=png"
end

return getPreviewImageUrl