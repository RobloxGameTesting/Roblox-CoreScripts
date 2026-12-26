local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local IconButton = Foundation.IconButton
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function TextFontButton(props)
	local tokens = useTokens()

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "auto-xy radius-circle",
	}, {
		Icon = React.createElement(IconButton, {
			icon = BuilderIcons.Icon.TextUppercaseALowercaseA,
			onActivated = props.onToggle,
			size = Foundation.Enums.InputSize.Medium,
			isCircular = true,
		}),

		Highlight = if props.expanded
			then React.createElement(View, {
				ZIndex = 2,
				tag = "size-full radius-circle",
				backgroundStyle = tokens.Color.State.Hover,
			})
			else nil,
	})
end

return TextFontButton