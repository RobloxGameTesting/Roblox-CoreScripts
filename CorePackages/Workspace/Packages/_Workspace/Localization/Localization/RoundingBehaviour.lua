local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent
local enumerate = require(parent.enumerate)

return enumerate("RoundingBehaviour", {
	"RoundToClosest",
	"Truncate",
})