local parent = script.Parent
local parent2 = parent.Parent.Parent
local parent3 = parent2.Parent

local StyleContext = require(parent.StyleContext)
local React = require(parent3.React)

local function useStyleMetadata()
	local style = React.useContext(StyleContext)
	if not style then
		return nil
	end
	return style.styleMetadata
end

return useStyleMetadata