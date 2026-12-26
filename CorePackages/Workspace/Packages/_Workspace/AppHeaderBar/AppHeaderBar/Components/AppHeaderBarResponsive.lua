local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)

local Cryo = require(parent2.Cryo)
local Responsive = require(parent2.Responsive)

local AppHeaderBarComponent = require(script.Parent.AppHeaderBarComponent)

local useStyle = UIBlox.Core.Style.useStyle
local useBreakpointXOrLarger = Responsive.useBreakpointXOrLarger
local usePreferredInput = Responsive.usePreferredInput

local Types = require(parent.Types)

local function AppHeaderBarResponsive(props)
	local breakpointXOrLarger = useBreakpointXOrLarger(Responsive.Keys.Medium)
	local breakpointXOrLarger2 = useBreakpointXOrLarger(Responsive.Keys.Large)
	local isDirectional = usePreferredInput() == Responsive.Input.Directional
	local style = useStyle()

	local tokens = style.Tokens
	local titleFontStyle = props.titleFontStyle
	local shouldRenderTitle = props.shouldRenderTitle
	local shouldRenderCenter = props.shouldRenderCenter
	local isTitleCentered = props.isTitleCentered
	local utilitiesGap = props.utilitiesGap
	local paddingTop = props.paddingTop
	local paddingBottom = props.paddingBottom
	local onMedia = props.onMedia

	local state = React.useMemo(
		function()
			local state = {
				title = if breakpointXOrLarger2 and isDirectional then Cryo.None else nil,
				renderCenter =
					if breakpointXOrLarger2 and not isDirectional or shouldRenderCenter then nil else Cryo.None,
				renderUserInfo = if breakpointXOrLarger2 then nil else Cryo.None,
				avatarActionIcon = if breakpointXOrLarger2 then Cryo.None else nil,
				searchActionIcon = if breakpointXOrLarger2 and not isDirectional then Cryo.None else nil,
				paddingTop = if breakpointXOrLarger2 and not paddingTop then UDim.new(0, tokens.Size.Size_400) else nil,
				paddingBottom =
					if breakpointXOrLarger2 and not paddingBottom then UDim.new(0, tokens.Size.Size_400) else nil,
				onMedia = if breakpointXOrLarger2 and isDirectional and onMedia == nil then true else nil,
			}

			if shouldRenderTitle then
				state.title = nil
			end

			local v
			if breakpointXOrLarger and not isTitleCentered then
				v = tokens.Typography.HeadingLarge
			else
				v = tokens.Typography.HeadingSmall
			end
			state.titleFontStyle = if titleFontStyle then nil else v

			local udim
			if breakpointXOrLarger then
				udim = UDim.new(0, tokens.Size.Size_600)
			else
				udim = UDim.new(0, tokens.Size.Size_400)
			end
			state.utilitiesGap = if utilitiesGap then nil else udim

			return state
		end,
		{
			breakpointXOrLarger,
			breakpointXOrLarger2,
			isDirectional,
			tokens,
			titleFontStyle,
			shouldRenderCenter,
			isTitleCentered,
			utilitiesGap,
			paddingTop,
			paddingBottom,
			onMedia,
		}
	)

	local joined = Cryo.Dictionary.join(props, state)
	return React.createElement(AppHeaderBarComponent, joined)
end

return AppHeaderBarResponsive