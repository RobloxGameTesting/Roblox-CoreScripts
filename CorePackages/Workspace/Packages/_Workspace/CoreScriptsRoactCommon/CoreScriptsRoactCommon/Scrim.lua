local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function Scrim(props, _)
	local tokens = useTokens()
	local scrim = tokens.Color.Common.Scrim

	return React.createElement(View, {
		tag = "size-full",
		backgroundStyle = scrim,
		Visible = props and props.Visible,
		ZIndex = props and props.ZIndex,
	})
end

return React.memo(React.forwardRef(Scrim))