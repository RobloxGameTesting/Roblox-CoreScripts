local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local enumerate = require(parent4.enumerate)

local strict = require(parent3.Utility.strict)

local itemIconType = enumerate("ItemIconType", {
	"AnimationBundle",
	"Bundle",
	"DynamicHead",
})

local restriction = enumerate("Restriction", {
	"Limited",
	"LimitedUnique",
	"Collectible",
})

local statusStyle = enumerate("StatusStyle", {
	"Alert",
	"Info",
	"PendingIcon",
	"AlertIcon",
})

return strict({
	ItemIconType = itemIconType,
	Restriction = restriction,
	StatusStyle = statusStyle,
}, script.Name)