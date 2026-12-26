local GameTile = script:FindFirstAncestor("GameTile")
local createGameTileHiddenStore = require(GameTile.HiddenGameTile.createGameTileHiddenStore)

local gameTileHiddenStores = {}

local function getGameTileHiddenStore(key: string)
	local gameTileHiddenStore = gameTileHiddenStores[key]
	if gameTileHiddenStore == nil then
		gameTileHiddenStores[key] = createGameTileHiddenStore()
		gameTileHiddenStore = gameTileHiddenStores[key]
	end
	return gameTileHiddenStore
end

return getGameTileHiddenStore