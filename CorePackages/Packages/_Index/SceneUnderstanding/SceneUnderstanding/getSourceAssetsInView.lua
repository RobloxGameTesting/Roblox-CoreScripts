local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local queryViewport = require(SceneUnderstanding.queryViewport)
local findSourceAssetsFromDescendant = require(SceneUnderstanding.findSourceAssetsFromDescendant)
local getSourceAssetsFromDescendants = require(SceneUnderstanding.getSourceAssetsFromDescendants)
local isSourceAsset = require(SceneUnderstanding.isSourceAsset)
local ViewportQueryOptions = require(SceneUnderstanding.options.ViewportQueryOptions)

local function getSourceAssetsInView(a, b)
	local viewport = queryViewport(a, function(p)
		return isSourceAsset(p) or #findSourceAssetsFromDescendant(p) > 0
	end, b)

	return getSourceAssetsFromDescendants(viewport)
end

return getSourceAssetsInView