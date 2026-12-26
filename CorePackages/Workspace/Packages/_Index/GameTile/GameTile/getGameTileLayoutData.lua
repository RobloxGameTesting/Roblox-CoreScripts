local GameTile = script:FindFirstAncestor("GameTile")

local GameTileTypes = require(GameTile.GameTileTypes)

local v = {}

local function getGameTileLayoutData(p, key: string?)
	if p and p.layoutDataBySort and key and key ~= "" and p.layoutDataBySort[key] then
		return p.layoutDataBySort[key]
	end

	if p and p.defaultLayoutData then
		return p.defaultLayoutData
	end

	return v
end

return getGameTileLayoutData