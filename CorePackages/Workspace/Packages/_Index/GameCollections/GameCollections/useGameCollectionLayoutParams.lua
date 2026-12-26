local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local Style = require(parent.Style)
local CollectionViews = require(parent.CollectionViews)
local GameCollectionLayoutCalculators = require(GameCollections.GameCollectionLayoutCalculators)
local CollectionViewTypes = CollectionViews.CollectionViewTypes
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local useCollectionLayoutParams = CollectionViews.useCollectionLayoutParams
local GameTile = require(parent.GameTile)
local GameTileLayoutType = GameTile.GameTileTypes.GameTileLayoutType

local dict = {
	[GameTileLayoutType.Event] = CollectionItemSize.Large,
	[GameTileLayoutType.Wide] = CollectionItemSize.Medium,
	[GameTileLayoutType.Narrow] = CollectionItemSize.Small,
}

local function useGameCollectionLayoutParams(key, p, flag: boolean?, p2, vector2: Vector2?)
	return useCollectionLayoutParams(
		dict[key] or CollectionItemSize.Small,
		p,
		flag,
		p2,
		GameCollectionLayoutCalculators,
		vector2
	)
end

return useGameCollectionLayoutParams