local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local enumerate = require(parent3.enumerate)

return enumerate(script.Name, {
	"State1",
	"State2",
	"State3",
	"State4",
})