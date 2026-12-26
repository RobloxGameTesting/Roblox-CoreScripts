local Drawer = script:FindFirstAncestor("Drawer")
local parent = Drawer.Parent
local React = require(parent.React)

local useTokens = require(parent.Foundation).Hooks.useTokens

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = useTokens()

	return React.createElement("TextButton", {
		ref = ref,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = props.transparencyBinding,
		BackgroundColor3 = tokens.Color.Common.Scrim.Color3,
		ClipsDescendants = false,
		Text = "",
		AutoButtonColor = false,
		ZIndex = props.zIndex,
		[React.Change.AbsoluteSize] = props.onSizeChanged,
		[React.Event.Activated] = props.onActivated,
		BorderSizePixel = 0,
		Modal = props.isModal,
	}, props.children)
end)

return forwardRef