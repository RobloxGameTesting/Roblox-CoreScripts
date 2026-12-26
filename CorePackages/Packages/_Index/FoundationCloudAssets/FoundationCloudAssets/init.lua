local script = script

local preloadAsset = require(script.preloadAsset)
local ConsolidatedAssets = require(script.Generated.ConsolidatedAssets)

return {
	Assets = ConsolidatedAssets,
	preloadAsset = preloadAsset,
}