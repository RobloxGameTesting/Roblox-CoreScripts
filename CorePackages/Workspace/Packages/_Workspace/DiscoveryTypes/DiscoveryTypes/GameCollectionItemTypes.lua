local DiscoveryTypes = script:FindFirstAncestor("DiscoveryTypes")

local parent = DiscoveryTypes.Parent
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning

return {
	GameCollectionItemType = {
		GameTile = "GameTile",
		SeeAllTile = "SeeAllTile",
		EmphasisTile = "EmphasisTile",
		TwoByOneTile = "TwoByOneTile",
		OneByTwoTile = FFlagLuaAppEnableNxMRoduxApportioning and "OneByTwoTile" or nil,
		Blank = "Blank",
	},

	AlignmentType = {
		RightPin = "RightPin",
		LeftPin = "LeftPin",
		Default = "Default",
	},

	SpanForItemType = if FFlagLuaAppEnableNxMRoduxApportioning
		then {
			EmphasisTile = { colSpan = 2, rowSpan = 2 },
			TwoByOneTile = { colSpan = 2, rowSpan = 1 },
			OneByTwoTile = { colSpan = 1, rowSpan = 2 },
		}
		else nil,
}