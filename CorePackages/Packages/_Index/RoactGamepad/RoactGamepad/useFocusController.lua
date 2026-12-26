local parent = script.Parent.Parent
local React = require(parent.React)

local FocusContext = require(script.Parent.FocusContext)

local function useFocusController()
	local focus = React.useContext(FocusContext)
	if focus then
		return focus.focusNode.focusController
	end
	return nil
end

return useFocusController