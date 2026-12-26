local GameTile = script:FindFirstAncestor("GameTile")

local GameTileTypes = require(GameTile.GameTileTypes)

local ItemLayoutDataParsingUtils = {}

function ItemLayoutDataParsingUtils.getWideImageAssetId(p)
	if
		p
		and p.primaryMediaAsset
		and p.primaryMediaAsset.wideImageAssetId
		and p.primaryMediaAsset.wideImageAssetId ~= ""
	then
		return p.primaryMediaAsset.wideImageAssetId
	end
	return nil
end

return ItemLayoutDataParsingUtils