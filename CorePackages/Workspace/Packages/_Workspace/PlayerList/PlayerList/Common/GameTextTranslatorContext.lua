local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)

local context = React.createContext(function(p: string)
	return p
end)

return context