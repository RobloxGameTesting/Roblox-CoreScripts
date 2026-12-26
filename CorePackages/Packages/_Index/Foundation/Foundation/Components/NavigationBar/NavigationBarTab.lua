local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local AvatarIcon = require(Foundation.Components.AvatarIcon)
local AvatarIconSize = require(Foundation.Enums.AvatarIconSize)
local Icon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local Orientation = require(Foundation.Enums.Orientation)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local StatusIndicator = require(Foundation.Components.StatusIndicator)
local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)
local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useNavigationBarVariants = require(script.Parent.useNavigationBarVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function NavigationBarTab(props, ref)
	local tokens = useTokens()
	local navigationBarVariants = useNavigationBarVariants(
		tokens,
		props.orientation,
		not props.isCapsule,
		props.hasLabel
	)
	local item = props.item

	local icon
	if typeof(item.icon) == "table" and item.icon.type == "Avatar" then
		icon = React.createElement(View, {
			tag = {
				["auto-xy radius-circle"] = true,
				["stroke-thick stroke-system-contrast"] = props.isActive,
				["stroke-standard stroke-emphasis"] = not props.isActive,
			},
			testId = `{props.testId}--avatar-ring`,
		}, {
			Avatar = React.createElement(AvatarIcon, {
				userId = item.icon.userId,
				size = AvatarIconSize.Large,
				testId = `{props.testId}--avatar`,
			}),
		})
	elseif typeof(item.icon) == "string" then
		icon = React.createElement(Icon, {
			name = item.icon,
			variant = if props.isActive then BuilderIcons.IconVariant.Filled else BuilderIcons.IconVariant.Regular,
			size = IconSize.Large,
			style = tokens.Color.Content.Emphasis,
			testId = `{props.testId}--icon`,
		})
	end

	local createElement = React.createElement
	local props2 = {
		LayoutOrder = props.LayoutOrder,
		tag = navigationBarVariants.tab.tag,
		onActivated = function()
			props.onActivated(item.id)
		end,
		stateLayer = { affordance = StateLayerAffordance.None },
		ref = ref,
		testId = props.testId,
	}
	local reactCreateElement = React.createElement
	local props3 = {
		tag = navigationBarVariants.tabContent.tag,
		padding = navigationBarVariants.tabContent.padding,
		testId = `{props.testId}--content`,
	}
	local createElement2 = React.createElement
	local props4 = {
		LayoutOrder = 1,
		tag = navigationBarVariants.media.tag,
	}
	local status

	if item.indicator then
		local createElement3 = React.createElement
		local props5

		if item.indicator.value ~= nil then
			props5 = {
				value = item.indicator.value,
				max = item.indicator.max or 99,
				variant = StatusIndicatorVariant.Emphasis,
				size = StatusIndicatorSize.Small,
				mask = if not props.isCapsule then tokens.Color.Common.NavigationBar else nil,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = if props.isCapsule
					then UDim2.new(1, -tokens.Size.Size_100, 0, 0)
					else UDim2.new(1, -tokens.Size.Size_150, 0, tokens.Size.Size_50),
				ZIndex = 2,
				testId = `{props.testId}--status`,
			}
		else
			props5 = {
				variant = StatusIndicatorVariant.Emphasis,
				size = StatusIndicatorSize.Small,
				mask = if not props.isCapsule then tokens.Color.Common.NavigationBar else nil,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = if props.isCapsule
					then UDim2.fromScale(1, 0)
					else UDim2.new(1, -tokens.Size.Size_50, 0, tokens.Size.Size_50),
				ZIndex = 2,
				testId = `{props.testId}--status`,
			}
		end

		status = createElement3(StatusIndicator, props5)
	else
		status = nil
	end

	local children = {
		Icon = icon,
		Status = status,
	}
	local children2 = {
		Media = createElement2(View, props4, children),

		Label = if props.hasLabel
			then React.createElement(Text, {
				LayoutOrder = 2,
				Text = item.text,
				tag = navigationBarVariants.label.tag,
				testId = `{props.testId}--label`,
			})
			else nil,
	}
	local children3 = {
		Content = reactCreateElement(View, props3, children2),
	}
	return createElement(View, props2, children3)
end

return React.memo(React.forwardRef(NavigationBarTab))