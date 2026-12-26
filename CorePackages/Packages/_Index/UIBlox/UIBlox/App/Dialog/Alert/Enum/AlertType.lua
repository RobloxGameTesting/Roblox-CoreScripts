local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local enumerate = require(parent5.enumerate)

return enumerate("AlertType", {
	"Informative",
	"Interactive",
	"Loading",
})