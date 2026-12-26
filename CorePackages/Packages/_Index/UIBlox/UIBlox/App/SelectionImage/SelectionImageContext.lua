local parent = script.Parent.Parent.Parent.Parent
local Roact = require(parent.Roact)

local context = Roact.createContext(function()
	return nil
end)

return context