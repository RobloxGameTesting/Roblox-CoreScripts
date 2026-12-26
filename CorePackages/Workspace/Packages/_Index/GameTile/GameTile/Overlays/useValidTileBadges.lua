local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local GameInfosReducer = require(parent.GameInfosRodux).GameInfosReducer
local React = require(parent.React)

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local getGameTileLayoutData = require(GameTile.getGameTileLayoutData)
local getValidTileBadges = require(GameTile.Overlays.getValidTileBadges)
local GameTileTypes = require(GameTile.GameTileTypes)

local function useValidTileBadges(key: string, p: string?, p2)
	local result = useSelector(function(p)
		return p.Personalization[GameInfosReducer.key][key]
	end)

	local gameTileLayoutData = getGameTileLayoutData(result, p)

	local validTileBadges = React.useMemo(
		function()
			local v

			if p2 then
				v = p2
			elseif gameTileLayoutData and gameTileLayoutData.tileBadgesByPosition then
				v = gameTileLayoutData.tileBadgesByPosition
			end

			if v then
				return getValidTileBadges(v)
			end

			return nil
		end,
		{
			gameTileLayoutData,
			p2,
		}
	)

	return validTileBadges
end

return useValidTileBadges