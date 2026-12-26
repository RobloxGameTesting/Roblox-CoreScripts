local parent = script.Parent.Parent.Parent.Parent.Parent
local enumerate = require(parent.enumerate)

local result = enumerate("NavigationDirection", {
	"IsLeft",
	"IsRight",
})

return result