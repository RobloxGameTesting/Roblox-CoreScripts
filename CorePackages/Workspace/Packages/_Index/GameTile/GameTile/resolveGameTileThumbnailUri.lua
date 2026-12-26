local GameTile = script:FindFirstAncestor("GameTile")

local formatExperienceIcon = require(GameTile.formatExperienceIcon)
local formatExperienceThumbnail = require(GameTile.formatExperienceThumbnail)
local resolveWideAssetId = require(GameTile.resolveWideAssetId)

local function resolveGameTileThumbnailUri(data)
	if data.useGridTile then
		local wideAssetId = resolveWideAssetId(data.perEntryWideAssetId, data.game, data.topicId)

		if not wideAssetId and not data.placeId then
			return nil
		end

		return formatExperienceThumbnail(wideAssetId, data.placeId, data.isEmphasized)
	end

	if not data.universeId then
		return data.iconUrl
	end

	return formatExperienceIcon(data.iconUrl, data.universeId)
end

return resolveGameTileThumbnailUri