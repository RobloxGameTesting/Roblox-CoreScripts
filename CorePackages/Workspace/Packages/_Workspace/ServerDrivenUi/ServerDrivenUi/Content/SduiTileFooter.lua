local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local TextSize = require(parent.TextSize)

local function SduiTileFooter(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local automaticSize = props.automaticSize
	local size = props.size
	local zIndex = props.zIndex
	local position = props.position
	local selectable = props.selectable

	local textSizeOffset = TextSize.getTextSizeStore(false).getTextSizeOffset(false)

	local tokens = useTokens()

	local fontStyle = props.fontStyle or tokens.Typography.BodyMedium
	local fontFace = normalizeFontFace(fontStyle.Font)
	local textColor = props.textColor or tokens.Color.Content.Default.Color3
	local udim
	if props.iconWidth then
		udim = UDim2.new(0, props.iconWidth, 0, props.iconWidth)
	else
		udim = UDim2.new(0, tokens.Size.Size_350, 0, tokens.Size.Size_350)
	end
	local iconColor = props.iconColor or textColor
	local yOffset = math.ceil(fontStyle.LineHeight * fontStyle.FontSize + textSizeOffset)

	local textIconGap = props.textIconGap or tokens.Gap.XSmall
	local sectionGap = props.sectionGap or tokens.Gap.Small

	local active = props.onActivated ~= nil

	local flag = not props.leftIcon
		and not props.leftIconComponent
		and not props.rightIcon
		and not props.rightIconComponent
		and not props.rightText

	if flag and not active then
		return React.createElement("TextLabel", {
			[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
			Position = position,
			AnchorPoint = anchorPoint,
			AutomaticSize = automaticSize or Enum.AutomaticSize.X,
			Size = size or UDim2.new(0, 0, 0, yOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
			ZIndex = zIndex,
			Text = props.leftText or "",
			FontFace = fontFace,
			TextSize = fontStyle.FontSize,
			TextTransparency = 0,
			TextColor3 = textColor,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.SplitWord,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, {
			UIFlexItem = props.leftTextFlexMode
				and React.createElement("UIFlexItem", { FlexMode = props.leftTextFlexMode })
				or nil,
		})
	end

	local hasRightIcon = props.rightIcon ~= nil or props.rightIconComponent ~= nil or props.rightText ~= nil

	return React.createElement(active and "TextButton" or "Frame", {
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
		Position = position,
		AnchorPoint = anchorPoint,
		AutomaticSize = automaticSize or Enum.AutomaticSize.X,
		Size = size or UDim2.new(0, 0, 0, yOffset),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		Text = active and "" or nil,
		TextTransparency = if active then 1 else nil,
		AutoButtonColor = if active then false else nil,
		[React.Event.Activated] = if active then props.onActivated else nil,
		Active = active,
		Selectable = selectable ~= nil and selectable,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.Name,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, textIconGap),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		["1_LeftIcon"] = props.leftIconComponent or props.leftIcon and React.createElement(ImageSetLabel, {
			LayoutOrder = 1,
			Size = udim,
			BackgroundTransparency = 1,
			ImageColor3 = iconColor,
			ImageTransparency = 0,
			Image = props.leftIcon,
		}) or nil,

		["2_LeftText"] = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = props.leftText or "",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, yOffset),
			FontFace = fontFace,
			TextSize = fontStyle.FontSize,
			TextTransparency = 0,
			TextColor3 = textColor,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.SplitWord,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		}, {
			UIFlexItem = props.leftTextFlexMode
				and React.createElement("UIFlexItem", { FlexMode = props.leftTextFlexMode })
				or nil,
			UIPadding = if hasRightIcon
				then React.createElement("UIPadding", {
					PaddingRight = UDim.new(0, sectionGap - textIconGap),
				})
				else nil,
		}),

		["3_RightIcon"] = props.rightIconComponent or props.rightIcon and React.createElement(ImageSetLabel, {
			LayoutOrder = 3,
			Size = udim,
			BackgroundTransparency = 1,
			ImageColor3 = iconColor,
			ImageTransparency = 0,
			Image = props.rightIcon,
		}) or nil,

		["4_RightText"] = props.rightText and React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = props.rightText or "",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, yOffset),
			FontFace = fontFace,
			TextSize = fontStyle.FontSize,
			TextTransparency = 0,
			TextColor3 = textColor,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.SplitWord,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 4,
		}, {
			UIFlexItem = React.createElement("UIFlexItem", {
				FlexMode = props.rightTextFlexMode or Enum.UIFlexMode.Shrink,
			}),
		}) or nil,
	})
end

return React.memo(SduiTileFooter)