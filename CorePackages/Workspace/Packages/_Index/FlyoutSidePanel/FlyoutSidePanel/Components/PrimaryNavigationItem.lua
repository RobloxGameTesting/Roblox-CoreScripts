local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local StatusIndicator = Foundation.StatusIndicator
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local Constants = require(script.Parent.Parent.Constants)

local FFlagFlyoutUseFoundationPrimaryNavItem = require(script.Parent.Parent.Flags.FFlagFlyoutUseFoundationPrimaryNavItem)

local getTestId = if not FFlagFlyoutUseFoundationPrimaryNavItem then require(parent.RoactUtils).getTestId else nil

local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local function PrimaryNavigationItem(props)
	local tokens = useTokens()
	local iconContainer
	if props.icon then
		iconContainer = React.createElement(
			Foundation.View,
			{ tag = "auto-xy padding-small", LayoutOrder = 1 },
			{
				Icon = React.createElement(Icon, {
					style = tokens.Color.Content.Emphasis,
					name = props.icon,
					size = IconSize.Medium,
				}),
			}
		)
	end

	local text
	if props.text then
		text = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.text,
			tag = "auto-xy padding-y-small text-align-x-left text-truncate-end text-title-large text-wrap content-emphasis",
		})
	end

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		PrimaryNavigationButton = if FFlagFlyoutUseFoundationPrimaryNavItem
			then React.createElement(
				Foundation.View,
				{
					tag = "row align-y-center gap-small size-full-0 auto-y radius-medium",
					onActivated = props.onActivated,
					testId = if FFlagLuaAppAddTestIdsForArrow and props.testId
						then `--core-ui-flyout-nav-item-{props.testId}`
						else nil,
				},
				{
					IconContainer = iconContainer,
					Text = text,
				}
			)
			else React.createElement(
				"TextButton",
				{
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = "",
					[React.Event.Activated] = props.onActivated,
					[React.Tag] = if FFlagLuaAppAddTestIdsForArrow
						then getTestId("core-ui-flyout-nav-item", props.testId)
						else nil,
				},
				{
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, tokens.Gap.Small),
					}),
					IconContainer = iconContainer,
					Text = text,
				}
			),
		StatusIndicator = if props.notificationCount
			then React.createElement(StatusIndicator, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -tokens.Gap.Medium, 0.5, 0),
				LayoutOrder = 3,
				value = props.notificationCount,
				variant = StatusIndicatorVariant.Emphasis,
				max = Constants.MAX_SHOWN_STATUS_INDICATOR_COUNT,
			})
			else nil,
	})
end

return PrimaryNavigationItem