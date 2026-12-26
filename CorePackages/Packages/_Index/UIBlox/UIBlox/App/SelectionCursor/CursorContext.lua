local parent = script.Parent.Parent.Parent.Parent
local React = require(parent.React)

local context = React.createContext({
	getCursor = function()
		return nil
	end,
	getCursorByType = function()
		return nil
	end,
})

return context