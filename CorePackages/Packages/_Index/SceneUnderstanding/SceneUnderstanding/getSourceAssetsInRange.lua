local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local findSourceAssetsFromDescendant = require(SceneUnderstanding.findSourceAssetsFromDescendant)
local getSourceAssetsFromDescendants = require(SceneUnderstanding.getSourceAssetsFromDescendants)
local isSourceAsset = require(SceneUnderstanding.isSourceAsset)
local RangeQueryOptions = require(SceneUnderstanding.options.RangeQueryOptions)

local function getSourceAssetsInRange(position: Vector3, p)
	local list = {}
	local rangeQueryOptions = RangeQueryOptions.new(p)

	for _, v in workspace:GetPartBoundsInRadius(position, rangeQueryOptions.maxDistance) do
		if isSourceAsset(v) or #findSourceAssetsFromDescendant(v) > 0 then
			table.insert(list, v)
		end
	end

	return getSourceAssetsFromDescendants(list)
end

return getSourceAssetsInRange