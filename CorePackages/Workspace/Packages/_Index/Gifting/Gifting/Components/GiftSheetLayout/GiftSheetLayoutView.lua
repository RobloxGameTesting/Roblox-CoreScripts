local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local IconButton = Foundation.IconButton
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View
local DialogSize = Foundation.Enums.DialogSize
local IconName = Foundation.Enums.IconName
local useTextSize = Foundation.Hooks.useTextSize
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset
local useTokens = Foundation.Hooks.useTokens
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local function useFooterLayout(captionText: string?)
	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()
	local captionSmall = tokens.Typography.CaptionSmall

	local state, setState = React.useState(0)
	local callback = React.useCallback(function(guiObject)
		local x = math.floor(guiObject.AbsoluteSize.X)
		setState(function(p: number)
			return if p == x then p else x
		end)
	end, {})

	local textSize = useTextSize(
		if state > 0 then captionText else nil,
		{ Font = captionSmall.Font, FontSize = captionSmall.FontSize + textSizeOffset },
		Vector2.new(state, math.huge)
	)

	local captionHeight = React.useMemo(function()
		if captionText == nil or state <= 0 then
			return 0
		end

		return captionSmall.LineHeight * (if textSize then textSize.Y else captionSmall.FontSize + textSizeOffset)
	end, { captionText, state, captionSmall, textSizeOffset, textSize })

	local medium = tokens.Padding.Medium
	local small = tokens.Margin.Small

	return {
		topInset = medium - small,
		captionHeight = captionHeight,
		onAbsoluteSizeChanged = if captionText then callback else nil,
	}
end

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useSheetFocusRoot(props)
	local onBack = props.onBack or props.onClose
	local eventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				object:cancel()
				onBack()
			end),
		}
		return byNavigateBack
	end, { onBack })

	return useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
		isAutoFocusRoot = true,
		isFocusable = props.isOpen,
	})
end

local function GiftSheetLayoutView(props)
	local hasActions = props.actions ~= nil or props.captionText ~= nil
	local footerLayout = useFooterLayout(props.captionText)
	local ref = useSheetFocusRoot(props)

	return React.createElement(Sheet.Root, {
		ref = ref,
		isOpen = props.isOpen,
		preferCenterSheet = true,
		size = DialogSize.Medium,
		centerSheetHeight = props.centerSheetHeight,
		snapPoints = props.snapPoints,
		onClose = props.onClose,
		testId = "GiftSheetLayoutView",
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			Back = if props.onBack
				then React.createElement(IconButton, {
					icon = IconName.ChevronLargeLeft,
					onActivated = props.onBack,
					testId = "gift-sheet-layout-back",
					LayoutOrder = 1,
				})
				else nil,

			Title = React.createElement(Text, {
				tag = "fill auto-y text-heading-small text-align-x-left content-emphasis",
				Text = props.titleText,
				testId = "gift-sheet-layout-title",
				LayoutOrder = 2,
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ testId = "gift-sheet-layout-content" },
			{
				Body = React.createElement(
					View,
					{
						tag = "col gap-medium size-full-0 auto-y padding-bottom-xsmall padding-top-xxsmall",
						testId = "gift-sheet-layout-body",
					},
					{
						Main = React.createElement(
							View,
							{ tag = "col size-full-0 auto-y", testId = "gift-sheet-layout-main", LayoutOrder = 1 },
							props.content
						),
					}
				),
			}
		),
		Actions = if hasActions
			then React.createElement(Sheet.Actions, {}, {
				Footer = React.createElement(View, {
					tag = "col gap-medium size-full-0 auto-y",
					padding = { top = UDim.new(0, footerLayout.topInset) },
					testId = "gift-sheet-layout-footer",
					onAbsoluteSizeChanged = footerLayout.onAbsoluteSizeChanged,
				}, {
					Actions = if props.actions
						then React.createElement(
							View,
							{ tag = "col size-full-0 auto-y", LayoutOrder = 1 },
							props.actions
						)
						else nil,

					Caption = if props.captionText
						then React.createElement(Text, {
							Size = UDim2.new(1, 0, 0, footerLayout.captionHeight),
							tag = "text-caption-small text-wrap text-align-x-left text-align-y-top content-muted",
							Text = props.captionText,
							testId = "gift-sheet-layout-caption",
							LayoutOrder = 2,
						})
						else nil,
				}),
			})
			else nil,
	})
end

return React.memo(GiftSheetLayoutView)