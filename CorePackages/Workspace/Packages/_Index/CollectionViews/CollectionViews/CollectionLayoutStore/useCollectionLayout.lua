local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local AppComposition = require(parent.AppComposition)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local CollectionLayoutStoreContext = require(CollectionViews.CollectionLayoutStore.CollectionLayoutStoreContext)
local getMainCollectionLayoutStore = require(CollectionViews.CollectionLayoutStore.getMainCollectionLayoutStore)

local function useCollectionLayout(p)
	local tokens = Foundation.Hooks.useTokens()
	local key = p or CollectionItemSize.Small

	local compositionLayout = AppComposition.useCompositionLayout()
	local collectionLayoutStore = React.useContext(CollectionLayoutStoreContext)
	local v = collectionLayoutStore or getMainCollectionLayoutStore(false)

	local itemsPerRow = SignalsReact.useSignalState(v.getItemsPerRow[key])

	return React.useMemo(function()
		return {
			margin = compositionLayout.margin,
			gutter = compositionLayout.gutter,
			carouselPeek = compositionLayout.carouselPeek,
			verticalGap = tokens.Gap.Large,
			itemsPerRow = itemsPerRow,
			getContainerWidth = v.getContainerWidth,
			getDesignSpaceContainerWidth = v.getDesignSpaceContainerWidth,
		}
	end, { compositionLayout, itemsPerRow, tokens, v })
end

return useCollectionLayout