local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local t = require(parent.t)

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MediaAssetStoreTypes = require(DataHydration.MediaAsset.MediaAssetStoreTypes)

local gameMediaResponseValidator = t.interface({
	data = t.array(MediaAssetStoreTypes.mediaAssetResponseItemValidator),
})

return { gameMediaResponseValidator = gameMediaResponseValidator }