local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local UiMode = require(parent.RobloxAppEnums).UiMode
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local useCursor = UIBlox.App.SelectionCursor.useCursor
local useScreenSize = require(parent.EconomyCommonCoreScriptHooks).useScreenSize
local constants = require(BulkPurchaseApp.constants)
local useCloseOnEscapeEffect = require(BulkPurchaseApp.Hooks.useCloseOnEscapeEffect)
local FFlagBulkPurchaseCloseOnEscape = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseCloseOnEscape)

local Scrim = require(script.Parent.Scrim)
local Box = require(script.Parent.Box)

local function CloseButton(props)
	local designTokens = useDesignTokens()
	local selectionImageObject = useCursor(UDim.new(0, designTokens.Radius.Medium), 0)

	return React.createElement(
		"TextButton",
		{
			Size = UDim2.fromOffset(designTokens.Size.Size_900, designTokens.Size.Size_900),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			[React.Event.Activated] = props.onActivated,
			Text = "",
			[React.Tag] = "data-testid=BulkPurchaseApp_FullPagePromptCloseButton",
			SelectionImageObject = selectionImageObject,
			Position = UDim2.fromScale(1, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		},
		React.createElement(ImageSetLabel, {
			Size = UDim2.fromOffset(designTokens.Size.Size_700, designTokens.Size.Size_700),
			BackgroundTransparency = 1,
			Image = Images["icons/navigation/close"],
			ImageColor3 = designTokens.Color.Content.Emphasis.Color3,
			ImageTransparency = designTokens.Color.Content.Emphasis.Transparency,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
		})
	)
end

local function fn(data)
	return {
		background = data.Color.Surface.Surface_0.Color3,
		padding = data.Size.Size_600,
		cornerRadius = data.Radius.Medium,
		headerFontStyle = data.Typography.HeadingSmall,
		headerColorStyle = data.Color.Content.Emphasis,
		headerMarginBottom = data.Size.Size_800,
		headerHeight = data.Size.Size_700,
	}
end

local forwardRef = React.forwardRef(function(props, ref)
	if FFlagBulkPurchaseCloseOnEscape then
		useCloseOnEscapeEffect("BulkPurchaseCloseFullPagePrompt", props.onClose)
	end

	local screenSize = useScreenSize()
	local designTokens = useDesignTokens(fn)
	local uiModeInfo = useUiModeInfo()
	local v
	if uiModeInfo.uiMode == UiMode.TenFoot then
		v = constants.MAX_WIDTH * constants.TEN_FOOT_MULTIPLIER
	else
		v = constants.MAX_WIDTH
	end
	local v2
	if uiModeInfo.uiMode == UiMode.TenFoot then
		v2 = constants.MAX_HEIGHT * constants.TEN_FOOT_MULTIPLIER
	else
		v2 = constants.MAX_HEIGHT
	end

	local flag = screenSize.X < constants.MOBILE_BREAKPOINT and screenSize.X < screenSize.Y

	return React.createElement(
		Scrim,
		{ ref = ref },
		React.createElement(Box, {
			padding = { designTokens.padding, designTokens.padding, designTokens.padding, designTokens.padding },
			cornerRadius = UDim.new(0, designTokens.cornerRadius),
			Size = UDim2.new(
				if flag then 1 else 0,
				if flag then 0 else math.min(v, screenSize.X),
				0,
				math.min(v2, screenSize.Y)
			),
			BackgroundColor3 = designTokens.background,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, if flag then 1 else 0.5),
			AnchorPoint = Vector2.new(0.5, if flag then 1 else 0.5),
		}, {
			Header = React.createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, designTokens.headerHeight),
				},
				React.createElement(StyledTextLabel, {
					fontStyle = designTokens.headerFontStyle,
					colorStyle = designTokens.headerColorStyle,
					textXAlignment = Enum.TextXAlignment.Center,
					textYAlignment = Enum.TextYAlignment.Center,
					text = props.title,
					size = UDim2.new(1, 0, 1, 0),
				}),
				React.createElement(CloseButton, { onActivated = props.onClose })
			),
			Content = React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, -designTokens.headerHeight - designTokens.headerMarginBottom),
				Position = UDim2.fromOffset(0, designTokens.headerHeight + designTokens.headerMarginBottom),
			}, props.children),
		})
	)
end)

return forwardRef