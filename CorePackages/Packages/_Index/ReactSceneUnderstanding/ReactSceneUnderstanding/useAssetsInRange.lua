local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local SceneUnderstanding = require(ReactSceneUnderstanding.Parent.SceneUnderstanding)

local SceneAnalysisContext = require(ReactSceneUnderstanding.SceneAnalysisContext)
local useSourceAssets = require(ReactSceneUnderstanding.useSourceAssets)

local function useAssetsInRange(rangeQueryOptions)
	local result = SceneAnalysisContext.use()

	local sourceAssets = useSourceAssets({
		rangeQueryOptions = rangeQueryOptions or result.rangeQueryOptions,
	})

	return sourceAssets.assetsInRange
end

return useAssetsInRange