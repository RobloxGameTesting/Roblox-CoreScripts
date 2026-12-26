local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Foundation = require(parent.Foundation)
local PeekView = require(parent.PeekView)
local peekView = PeekView.PeekView
local PeekViewState = PeekView.PeekViewState
local React = require(parent.React)

local useNavigation = require(parent.Navigation).useNavigation
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local function InfoPeekView(props)
	local navigationProps = useNavigationProps(function(_, p)
		return {
			title = p.title,
			body = p.body,
		}
	end)

	local ref = React.useRef(nil)

	local navigation = useNavigation()
	local tokens = useTokens()

	local title = props.title or navigationProps.title
	local body = props.body or navigationProps.body

	local headingSmall = tokens.Typography.HeadingSmall
	local emphasis = tokens.Color.Content.Emphasis
	local bodyLarge = tokens.Typography.BodyLarge
	local default = tokens.Color.Content.Default

	local viewStateChanged = React.useCallback(function(p, _)
		if p == PeekViewState.Closed or p == PeekViewState.Hidden then
			navigation.goBack()
		end
	end, { navigation })

	return React.createElement(peekView, {
		briefViewContentHeight = UDim.new(0, 0),
		contentFrameRef = ref,
		hasScrim = true,
		mountAsFullView = true,
		returnToFullView = true,
		showDraggerInClosedState = false,
		thumbstickScrollEnabled = true,
		viewStateChanged = viewStateChanged,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Padding.Medium),
		}),
		ContentPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.XXLarge),
			PaddingLeft = UDim.new(0, tokens.Padding.XXLarge),
			PaddingRight = UDim.new(0, tokens.Padding.XXLarge),
			PaddingBottom = UDim.new(0, tokens.Padding.XXLarge),
		}),
		TitleText = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = title,
			FontFace = normalizeFontFace(headingSmall.Font),
			TextSize = headingSmall.FontSize,
			TextColor3 = emphasis.Color3,
			TextTransparency = emphasis.Transparency,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		}),
		BodyText = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = body,
			FontFace = normalizeFontFace(bodyLarge.Font),
			TextSize = bodyLarge.FontSize,
			TextColor3 = default.Color3,
			TextTransparency = default.Transparency,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
		}),
	})
end

return InfoPeekView