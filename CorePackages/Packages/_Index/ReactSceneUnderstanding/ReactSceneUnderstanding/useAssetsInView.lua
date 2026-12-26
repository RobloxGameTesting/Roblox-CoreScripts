local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local SceneUnderstanding = require(ReactSceneUnderstanding.Parent.SceneUnderstanding)

local SceneAnalysisContext = require(ReactSceneUnderstanding.SceneAnalysisContext)
local useSourceAssets = require(ReactSceneUnderstanding.useSourceAssets)

local function useAssetsInView(viewportQueryOptions)
	local result = SceneAnalysisContext.use()

	local sourceAssets = useSourceAssets({
		viewportQueryOptions = viewportQueryOptions or result.viewportQueryOptions,
	})

	return sourceAssets.assetsInView
end

return useAssetsInView