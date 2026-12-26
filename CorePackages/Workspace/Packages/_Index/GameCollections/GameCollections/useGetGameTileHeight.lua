local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local React = require(parent.React)
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local GameTile = require(parent.GameTile)
local GameTileConstants = GameTile.GameTileConstants
local Responsive = require(parent.Responsive)
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local GameCollectionLayoutCalculators = require(GameCollections.GameCollectionLayoutCalculators)

local FFlagLuaAppFixHomeGridPlaceholderFlowIssues = require(parent.SharedFlags).FFlagLuaAppFixHomeGridPlaceholderFlowIssues
local FFlagLuaAppNarrowTileHideRating = require(parent.SharedFlags).FFlagLuaAppNarrowTileHideRating
local FFlagLuaAppNarrowTileHidePlayerCount = require(parent.SharedFlags).FFlagLuaAppNarrowTileHidePlayerCount

local function useGetGameTileHeight(
	flag: boolean?,
	key,
	flag2: boolean?,
	flag3: boolean?,
	flag4: boolean?,
	p: number?,
	p2: number?,
	p3: number?,
	flag5: boolean?
)
	local designTokens = useDesignTokens()

	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)

	local v
	if FFlagLuaAppFixHomeGridPlaceholderFlowIssues then
		v = breakpointXOrSmaller
			and p
			and p > 0
			and not ((FFlagLuaAppNarrowTileHideRating or FFlagLuaAppNarrowTileHidePlayerCount) and flag5)
	else
		v = breakpointXOrSmaller
			and p > 0
			and not ((FFlagLuaAppNarrowTileHideRating or FFlagLuaAppNarrowTileHidePlayerCount) and flag5)
	end

	local metadataTextLines = if v
		then GameTileConstants.TileTextLines[key].largeMetadataTextLines
		else GameTileConstants.TileTextLines[key].metadataTextLines

	return React.useCallback(
		function(p4: number)
			return GameCollectionLayoutCalculators.calculateTileHeightFromWidth(
				p4,
				flag,
				key,
				designTokens,
				flag2,
				flag3,
				flag4,
				p,
				p2,
				p3,
				metadataTextLines
			)
		end,
		{
			designTokens,
			flag,
			key,
			flag2,
			flag3,
			flag4,
			p,
			p2,
			p3,
			metadataTextLines,
			if FFlagLuaAppNarrowTileHideRating or FFlagLuaAppNarrowTileHidePlayerCount then flag5 else nil,
		}
	)
end

return useGetGameTileHeight