local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local AppPageShell = require(parent.AppPageShell)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local Responsive = require(parent.Responsive)

local scrollToTop = AppPageShell.scrollToTop
local backToTopClickEvent = DiscoveryAnalytics.Events.backToTopClickEvent
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local CursorType = Foundation.Enums.CursorType
local useLocalization = Localization.Hooks.useLocalization

local FFlagAppPageShellScrollToTopFocus = require(parent.SharedFlags).FFlagAppPageShellScrollToTopFocus
local selectionOrder = if FFlagAppPageShellScrollToTopFocus then 1_000_000 else math.huge

local function scrollBackWithFocus(current)
	local tween = TweenService:Create(current, TweenInfo.new(0.3), {
		CanvasPosition = Vector2.new(0, 0),
	})
	tween:Play()
	tween.Completed:Connect(function()
		GuiService:Select(current)
	end)
end

local function BackToTopButton(props)
	local tokens = useTokens()
	local selectionImageObject = useCursor(CursorType.RoundedRect)

	local isDirectional =
		if FFlagAppPageShellScrollToTopFocus then nil else Responsive.useLastInput() == Responsive.Input.Directional
	local localization = useLocalization({ backToTop = "Feature.GamePage.Action.BackToTop" })

	local callback = React.useCallback(function()
		local current = props.scrollingFrameRef.current
		if not current then
			return
		end

		if FFlagAppPageShellScrollToTopFocus then
			scrollToTop(current)
		elseif UserGameSettings.ReducedMotion then
			current.CanvasPosition = Vector2.new(0, 0)
		elseif isDirectional then
			scrollBackWithFocus(current)
		else
			current:ScrollToTop()
		end

		backToTopClickEvent(props.pageContext)
	end, { props.scrollingFrameRef, props.pageContext, isDirectional })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 70),
		LayoutOrder = props.layoutOrder,
	}, {
		BackToTopButton = React.createElement("TextButton", {
			Size = UDim2.new(0.5, 0, 0, 30),
			Position = UDim2.new(0.25, 0, 0, 20),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			SelectionOrder = selectionOrder,
			Text = localization.backToTop,
			FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
			TextSize = tokens.Typography.BodyLarge.FontSize,
			TextColor3 = tokens.Color.Content.Emphasis.Color3,
			TextTransparency = tokens.Color.Content.Emphasis.Transparency,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			SelectionImageObject = selectionImageObject,
			[React.Event.Activated] = callback,
		}),
	})
end

return BackToTopButton