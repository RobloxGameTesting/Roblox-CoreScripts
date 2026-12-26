local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local CollectionItemSize = require(CollectionViews.CollectionViewTypes).CollectionItemSize
local useCollectionLayoutParams = require(CollectionViews.useCollectionLayoutParams)
local formFactor = require(parent.FormFactor).Enums.FormFactor
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local DiscoveryTypes = require(parent.DiscoveryTypes)
local AppComposition = require(parent.AppComposition)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppCompositionAlways = SharedFlags.FFlagLuaAppCompositionAlways

local GAME_CAROUSEL_SIDE_COMPACT_PADDING = DiscoveryTypes.Constants.GAME_CAROUSEL_SIDE_COMPACT_PADDING
local GAME_CAROUSEL_SIDE_WIDE_PADDING = DiscoveryTypes.Constants.GAME_CAROUSEL_SIDE_WIDE_PADDING

local function usePageSideMargin(p, flag: boolean?)
	local margin = AppComposition.useCompositionLayout().margin

	if FFlagLuaAppCompositionAlways then
		return margin
	end

	local compact = useSelector(function(p)
		return p.FormFactor
	end)

	local appPolicy = useAppPolicy(function(p)
		return p.useGridPageLayout()
	end)
	local v

	if appPolicy then
		v = nil
	else
		v = {
			sideMargin = if compact == formFactor.COMPACT
				then GAME_CAROUSEL_SIDE_COMPACT_PADDING
				else GAME_CAROUSEL_SIDE_WIDE_PADDING,
		}
	end
	local collectionLayoutParams = useCollectionLayoutParams(CollectionItemSize.Small, p, false, v)

	if flag then
		return margin
	end

	return collectionLayoutParams.sideMargin
end

return usePageSideMargin