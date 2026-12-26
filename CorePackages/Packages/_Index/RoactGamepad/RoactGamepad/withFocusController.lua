local parent = script.Parent.Parent
local Roact = require(parent.Roact)

local FocusContext = require(script.Parent.FocusContext)

local function FocusControllerConsumer(props)
	return Roact.createElement(FocusContext.Consumer, {
		render = function(focusController)
			local focusController2 = if focusController then focusController.focusNode.focusController else nil

			return props.render(focusController2)
		end,
	})
end

local function withFocusController(render)
	return Roact.createElement(FocusControllerConsumer, { render = render })
end

return withFocusController