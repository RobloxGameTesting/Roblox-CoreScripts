local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local enumerate = require(parent3.enumerate)

return enumerate("StandardButtonSize", {
	"Regular",
	"Small",
	"XSmall",
})