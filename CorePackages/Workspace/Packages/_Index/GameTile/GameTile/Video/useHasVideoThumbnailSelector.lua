local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local GameInfosReducer = require(parent.GameInfosRodux).GameInfosReducer

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local getGameTileLayoutData = require(GameTile.getGameTileLayoutData)
local getLayoutDataVideo = require(GameTile.getLayoutDataVideo)

local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback

local function useHasVideoThumbnailSelector(key: string, p: string?): boolean
	local result = useSelector(function(p)
		return p.Personalization[GameInfosReducer.key][key]
	end)

	local gameTileLayoutData = getGameTileLayoutData(result, p)
	if FFlagLuaAppHomeMomentVideoFallback then
		local layoutDataVideo = getLayoutDataVideo(gameTileLayoutData)
		return layoutDataVideo ~= nil and layoutDataVideo.assetId ~= nil
	end

	local wideVideoAssetId = gameTileLayoutData
		and gameTileLayoutData.primaryMediaAsset
		and gameTileLayoutData.primaryMediaAsset.wideVideoAssetId

	return wideVideoAssetId ~= nil
end

return useHasVideoThumbnailSelector