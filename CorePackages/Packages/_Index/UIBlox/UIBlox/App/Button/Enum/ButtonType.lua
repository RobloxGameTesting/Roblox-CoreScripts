local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local enumerate = require(parent4.enumerate)

return enumerate("ButtonType", {
	"Alert",
	"PrimaryContextual",
	"PrimarySystem",
	"Secondary",
})