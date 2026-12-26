local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent
local Roact = require(parent3.Roact)

return Roact.createContext({
	config = {},
	breakpoint = nil,
	kind = nil,
	scrollable = false,
	multiLine = false,
	relativeHeight = nil,
	subPixelOffset = 0,
})