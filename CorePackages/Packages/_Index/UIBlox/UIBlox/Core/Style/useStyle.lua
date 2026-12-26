local parent = script.Parent
local parent2 = parent.Parent.Parent
local parent3 = parent2.Parent

local StyleTypes = require(parent2.App.Style.StyleTypes)
local StyleContext = require(parent.StyleContext)
local React = require(parent3.React)

local function useStyle()
	local style = React.useContext(StyleContext)
	return style.style
end

return useStyle