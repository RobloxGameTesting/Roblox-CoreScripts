local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local function autoFocusNavigation(p, _: number?)
	return function(props)
		local ref = React.useRef(nil)
		local currents = {}
		local autoFocus = FocusNavigationUtils.useAutoFocus(currents, 0.1)
		local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
		React.useEffect(function()
			currents[1] = ref.current
			local result
			if focusNavigation and focusNavigation.focusedGuiObject:getValue() ~= nil and autoFocus then
				result = autoFocus()
			end
			return function()
				if result then
					result.cancel()
				end
			end
		end, { autoFocus })
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Selectable = false,
			ref = ref,
		}, { content = React.createElement(p, props) })
	end
end

return autoFocusNavigation