local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local context = Roact.createContext({
	absoluteSize = Vector2.new(0, 0),
	insets = {
		top = 0,
		left = 0,
		bottom = 0,
		right = 0,
	},
})

return context