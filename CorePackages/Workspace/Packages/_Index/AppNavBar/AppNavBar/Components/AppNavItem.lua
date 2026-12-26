local parent = script.Parent.Parent
local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local UIBlox = require(parent2.UIBlox)
local Localization = require(parent2.Localization)
local SharedFlags = require(parent2.SharedFlags)
local Responsive = require(parent2.Responsive)

local usePreferredInput = Responsive.usePreferredInput
local Input = Responsive.Input

local useStyle = UIBlox.Core.Style.useStyle
local ControlState = UIBlox.Core.Control.Enum.ControlState
local NavigationTab = UIBlox.App.Navigation.NavigationTab
local NavigationTabLayout = UIBlox.App.Navigation.Enum.NavigationTabLayout
local useLocalization = Localization.Hooks.useLocalization

local FFlagShrinkAppNavBar = SharedFlags.FFlagShrinkAppNavBar
local FFlagEnableNavRailTooltipAndTruncation = SharedFlags.FFlagEnableNavRailTooltipAndTruncation

local function arePropsEqual(a, b)
	local v = Cryo.Dictionary.equals(a.item, b.item)
		and (FFlagShrinkAppNavBar or a.systemBarLabelTextSizeBinding == b.systemBarLabelTextSizeBinding)
		and a.isChecked == b.isChecked
		and a.isCenterPositioned == b.isCenterPositioned
		and a.hasLabel == b.hasLabel
	if FFlagEnableNavRailTooltipAndTruncation then
		v = v
			and a.width == b.width
			and a.fillWidth == b.fillWidth
			and a.enableTooltip == b.enableTooltip
			and a.tooltipSide == b.tooltipSide
			and a.tooltipAlign == b.tooltipAlign
			and a.tooltipOffset == b.tooltipOffset
	end
	return v
end

local function AppNavItem(props)
	local tokens = useStyle().Tokens
	local localization = useLocalization({ labelText = props.item.labelText })
	local state, setState = React.useState(ControlState.Initialize)

	local preferredInput
	if FFlagEnableNavRailTooltipAndTruncation then
		preferredInput = usePreferredInput()
	end

	local captionSmall = tokens.Typography.CaptionSmall
	local binding = if FFlagShrinkAppNavBar then nil else props.systemBarLabelTextSizeBinding.default:getBinding()
	if not FFlagShrinkAppNavBar then
		React.useEffect(function()
			props.systemBarLabelTextSizeBinding.default:setTextToMaxSize(
				localization.labelText or "",
				captionSmall.Font,
				Vector2.new(tokens.Size.Size_1200, tokens.Size.Size_1200),
				tokens.FontSize.FontSize_300
			)
		end, { binding, localization.labelText, tokens })
	end

	local isTouch = FFlagEnableNavRailTooltipAndTruncation and preferredInput == Input.Touch

	return React.createElement(NavigationTab, {
		iconImage = props.item.iconImage,
		iconCheckedImage = props.item.iconCheckedImage,
		renderIcon = if props.item.renderIcon
			then function(flag: boolean)
				return props.item.renderIcon(flag, state)
			end
			else nil,

		hasLabel = props.hasLabel,
		labelText = localization.labelText,
		labelTypography = if FFlagShrinkAppNavBar
			then tokens.Typography.CaptionSmall
			else {
				Font = captionSmall.Font,
				FontSize = binding,
				LineHeight = captionSmall.LineHeight,
				LetterSpacing = captionSmall.LetterSpacing,
			},
		labelMaxTextSize = if isTouch then captionSmall.FontSize else nil,
		isChecked = props.isChecked,
		badgeVariant = props.item.badgeVariant,
		badgeValue = props.item.badgeValue,
		layout = NavigationTabLayout.Stacked,
		anchorPoint = if props.isCenterPositioned then Vector2.new(0.5, 0.5) else nil,
		position = if props.isCenterPositioned then UDim2.fromScale(0.5, 0.5) else nil,
		onActivated = props.item.onActivated,
		onStateChanged = if props.item.renderIcon
			then function(_, p)
				setState(p)
			end
			else nil,

		width = if FFlagEnableNavRailTooltipAndTruncation then props.width else nil,
		fillWidth = if FFlagEnableNavRailTooltipAndTruncation then props.fillWidth else nil,
		enableTooltip = if FFlagEnableNavRailTooltipAndTruncation then props.enableTooltip else nil,
		tooltipSide = if FFlagEnableNavRailTooltipAndTruncation then props.tooltipSide else nil,
		tooltipAlign = if FFlagEnableNavRailTooltipAndTruncation then props.tooltipAlign else nil,
		tooltipOffset = if FFlagEnableNavRailTooltipAndTruncation then props.tooltipOffset else nil,
	})
end

return React.memo(AppNavItem, arePropsEqual)