local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)
local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local CollectionItemSize = CollectionViewTypes.CollectionItemSize

local useCollectionLayoutParamsComputed = require(CollectionViews.useCollectionLayoutParamsComputed)

local function useCollectionLayoutConfig(p, p2: number?)
	local collectionLayoutParamsComputed = useCollectionLayoutParamsComputed(p, p2)

	local result = React.useMemo(function()
		local result = {}

		for _, v in CollectionItemSize do
			result[v] = collectionLayoutParamsComputed(v)
		end

		return result
	end, { collectionLayoutParamsComputed })

	return result
end

return useCollectionLayoutConfig