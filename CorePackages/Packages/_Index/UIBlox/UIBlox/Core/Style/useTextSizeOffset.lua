local parent = script.Parent
local parent2 = parent.Parent.Parent
local parent3 = parent2.Parent

local StyleContext = require(parent.StyleContext)
local React = require(parent3.React)

local function useTextSizeOffset()
	local style = React.useContext(StyleContext)
	return style.derivedValues.textSizeOffset
end

return useTextSizeOffset