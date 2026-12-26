local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local Constants = require(Package.Common.Constants)
local usePreferredBackgroundStyle = require(Package.Hooks.usePreferredBackgroundStyle)

local function LeaderboardRowShell(props)
	local tokens = useTokens()
	local backgroundStyle = usePreferredBackgroundStyle(tokens.Color.OverMedia.OverMedia_100)

	local flexTag = props.flexTag or Constants.ROW_FLEX_TAG
	local children = {
		RowContent = React.createElement(View, { tag = `size-full {flexTag}` }, props.children),
	}

	if props.isHighlighted then
		children.Highlight = React.createElement(View, {
			backgroundStyle = backgroundStyle,
			tag = "size-full",
			ZIndex = 0,
		})
	end

	if props.showDivider then
		children.Divider = React.createElement(Foundation.Divider, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
		})
	end

	local selection = props.selection
	if selection == nil then
		selection = if props.onActivated then Constants.SELECTABLE else Constants.NOT_SELECTABLE
	end

	return React.createElement(
		View,
		{
			Size = UDim2.new(1, 0, 0, props.rowHeight),
			LayoutOrder = props.layoutOrder,
			onActivated = props.onActivated,
			ref = props.rowRef,
			selection = selection,
			testId = "leaderboard-row-shell",
		},
		children
	)
end

return React.memo(LeaderboardRowShell)