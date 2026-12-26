local PeekView = script:FindFirstAncestor("PeekView")
local parent = PeekView.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local ReactOtter = require(parent.ReactOtter)
local defineFastFlag = game:DefineFastFlag("RemovePeekViewScrimBorder", false)

local forwardRef = React.forwardRef(function(props, ref)
	local designTokens = useDesignTokens()

	local state, setState = React.useState(true)
	local backgroundTransparency, fn = ReactOtter.useAnimatedBinding(1)
	React.useEffect(function()
		fn(ReactOtter.spring(if state then 0.35 else 1))
	end, { state })

	return React.createElement("TextButton", {
		ref = ref,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = backgroundTransparency,
		BackgroundColor3 = designTokens.Color.Common.Scrim.Color3,
		ClipsDescendants = false,
		Text = "",
		AutoButtonColor = false,
		[React.Event.Activated] = function()
			if props.onActivated then
				props.onActivated()
			end
			setState(not state)
		end,
		[React.Change.AbsoluteSize] = props.onSizeChanged,
		BorderSizePixel = if defineFastFlag then 0 else nil,
	}, props.children)
end)

return forwardRef