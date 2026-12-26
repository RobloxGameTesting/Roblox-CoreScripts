local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local t = require(parent.t)

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local mediaAssetResponseItemValidator = t.interface({
	imageId = t.optional(t.union(t.number, t.string)),
	assetTypeId = t.optional(t.number),
	videoId = t.optional(t.union(t.number, t.string)),
	videoHash = t.optional(t.string),
	videoTitle = t.optional(t.string),
})

return { mediaAssetResponseItemValidator = mediaAssetResponseItemValidator }