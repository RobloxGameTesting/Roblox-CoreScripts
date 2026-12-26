local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local combineReactTags = RoactUtils.combineReactTags

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local Responsive = require(parent.Responsive)

local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local IconWithTooltip = require(parent.AppBlox).IconWithTooltip

local SduiTextIconRow = require(ServerDrivenUi.Content.SduiTextIconRow)

local FoundationImages = require(parent.FoundationImages)
local Images = FoundationImages.Images
local GetImageData = require(parent.RobloxAppAssets).GetImageData

local FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage
local defineFastFlag = game:DefineFastFlag("LuaAppSduiSeeAllArrowIconMigration2", false)

local function SduiSectionHeader(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local automaticSize = props.automaticSize
	local size = props.size
	local zIndex = props.zIndex
	local position = props.position

	local tokens = useTokens()

	local titleFontStyle = props.titleFontStyle or tokens.Typography.HeadingSmall
	local titleColor = props.titleColor or tokens.Color.Content.Emphasis
	local subtitleFontStyle = props.subtitleFontStyle or tokens.Typography.BodyMedium
	local subtitleColor = props.subtitleColor or tokens.Color.Content.Default

	local verticalGap = props.verticalGap or tokens.Gap.XXSmall
	local small = tokens.Gap.Small

	local gap = props.titleGap or tokens.Gap.XXSmall
	local iconWidth = props.titleIconWidth or tokens.Size.Size_600

	local flag = props.subtitleText ~= nil and props.subtitleText ~= "" or props.subtitleComponent ~= nil
	local activated = if props.onSubtitleActivated then props.onSubtitleActivated else props.onTitleActivated

	local subtitleGap = props.subtitleGap or tokens.Gap.XXSmall
	local subtitleIconWidth = props.subtitleIconWidth or tokens.Size.Size_400

	local size_700 = tokens.Size.Size_700

	local preferredInput = Responsive.usePreferredInput()
	local allowInteractionForDirectionalInput = props.allowInteractionForDirectionalInput
		or preferredInput ~= Responsive.Input.Directional

	local hasInfoText = allowInteractionForDirectionalInput and (props.infoText ~= nil or props.iconComponent)
	local hasOnTitleActivated = allowInteractionForDirectionalInput and props.onTitleActivated ~= nil
	local selectable = allowInteractionForDirectionalInput and (hasOnTitleActivated or props.onSubtitleActivated ~= nil)

	local v

	if defineFastFlag then
		v = props.titleIcon
		if
			v
			and (
				v == GetImageData("LuaApp/icons/GameDetails/navigation/pushRight_small")
				or v == Images["icons/navigation/pushRight_small"]
			)
		then
			v = Images["icons/actions/cycleRight"]
			iconWidth = tokens.Size.Size_500
			gap = tokens.Gap.XSmall
		end
	end

	local iconWithTooltip
	if props.iconComponent then
		iconWithTooltip = React.createElement(
			View,
			{ tag = "auto-xy", LayoutOrder = 2 },
			{ IconComponent = props.iconComponent }
		)
	else
		iconWithTooltip = props.iconComponent
	end

	local combinedReactTags
	if FFlagLuaAppEnableSduiHomePage then
		combinedReactTags = combineReactTags(props.tag, if props.testId then `data-testid={props.testId}` else nil)
	end

	return React.createElement("Frame", {
		Position = position,
		AnchorPoint = anchorPoint,
		AutomaticSize = automaticSize or Enum.AutomaticSize.Y,
		Size = size or UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		[React.Tag] = if FFlagLuaAppEnableSduiHomePage then combinedReactTags
			elseif props.testId then `data-testid={props.testId}`
			else nil,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, small),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		LeftContentFrame = React.createElement(hasOnTitleActivated and "TextButton" or "Frame", {
			LayoutOrder = 1,
			Text = hasOnTitleActivated and "" or nil,
			TextTransparency = if hasOnTitleActivated then 1 else nil,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = if hasOnTitleActivated then false else nil,
			[React.Event.Activated] = if hasOnTitleActivated then props.onTitleActivated else nil,
			Active = hasOnTitleActivated,
			Selectable = hasOnTitleActivated,
		}, {
			UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink }),
			UIListLayout = React.createElement("UIListLayout", {
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				SortOrder = Enum.SortOrder.Name,
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, verticalGap),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			ContentRow1 = props.titleComponent or React.createElement(SduiTextIconRow, {
				gap = gap,
				text = props.titleText,
				fontStyle = titleFontStyle,
				textColor = titleColor.Color3,
				textFlexMode = Enum.UIFlexMode.Shrink,
				icon =
					if allowInteractionForDirectionalInput then (if defineFastFlag then v else props.titleIcon) else nil,

				iconWidth = iconWidth,
				iconColor = titleColor.Color3,
				selectable = hasOnTitleActivated,
				testId = "--sdui-section-header-title",
			}) or nil,

			ContentRow2 = props.subtitleComponent or flag and React.createElement(SduiTextIconRow, {
				onActivated = activated,
				gap = subtitleGap,
				text = props.subtitleText,
				fontStyle = subtitleFontStyle,
				textColor = subtitleColor.Color3,
				textFlexMode = Enum.UIFlexMode.Shrink,
				icon = if allowInteractionForDirectionalInput then props.subtitleIcon else nil,
				iconWidth = subtitleIconWidth,
				iconColor = subtitleColor.Color3,
				selectable = selectable,
				testId = "--sdui-section-header-subtitle",
			}) or nil,
		}),

		IconWithTooltip = iconWithTooltip or hasInfoText and props.infoText and React.createElement(IconWithTooltip, {
			layoutOrder = 2,
			tooltipOrientation = TooltipOrientation.Bottom,
			hoverText = props.infoText,
			triggerPointName = "IconWithTooltip",
			onActivateTooltip = props.onInfoIconActivated,
			supportVR = true,
			supportTenFootUi = true,
			size = UDim2.new(0, size_700, 0, size_700),
			position = if flag then UDim2.new(1, 0, 0, 0) else UDim2.new(1, 0, 0.5, 0),
			anchorPoint = if flag then Vector2.new(1, 0) else Vector2.new(1, 0.5),
		}) or nil,

		RightComponent = if FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint and props.rightComponent
			then React.createElement(
				View,
				{ LayoutOrder = 3, tag = "auto-xy" },
				{ RightComponent = props.rightComponent }
			)
			else nil,
	})
end

return React.memo(SduiSectionHeader)