local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local isSourceAsset = require(SceneUnderstanding.isSourceAsset)
local findSourceAssetsFromDescendant = require(SceneUnderstanding.findSourceAssetsFromDescendant)

local function getSourceAssetsFromDescendants(sourceAssets)
	local sourceAssets2 = {}

	for _, sourceAsset in sourceAssets do
		if isSourceAsset(sourceAsset) then
			table.insert(sourceAssets2, sourceAsset)
		end

		for _, sourceAsset2 in findSourceAssetsFromDescendant(sourceAsset) do
			if not table.find(sourceAssets2, sourceAsset2) then
				table.insert(sourceAssets2, sourceAsset2)
			end
		end
	end

	return sourceAssets2
end

return getSourceAssetsFromDescendants