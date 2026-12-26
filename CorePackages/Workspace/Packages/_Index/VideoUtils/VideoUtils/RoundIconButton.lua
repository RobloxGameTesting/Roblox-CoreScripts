local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function RoundIconButton(props)
	local tokens = useTokens()

	return React.createElement(View, {
		tag = "auto-xy bg-over-media-100 radius-circle padding-medium",
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		ZIndex = props.ZIndex,
		onActivated = props.onActivated,
		selection = if props.Selectable ~= nil then { Selectable = props.Selectable } else nil,
	}, {
		Icon = React.createElement(Icon, {
			name = props.icon,
			size = IconSize.Medium,
			style = tokens.Color.Content.Emphasis,
		}),
	})
end

return RoundIconButton