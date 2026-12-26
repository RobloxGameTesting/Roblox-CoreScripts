local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local Style = require(parent.Style)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

return {
	CollectionItemSize = {
		XSmall = "XSmall",
		Small = "Small",
		Medium = "Medium",
		Large = "Large",
		XLarge = "XLarge",
	},
}