local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local CollectionViews = require(parent.CollectionViews)
local checkAndFormatPossibleLink = CollectionViews.checkAndFormatPossibleLink
local TextSize = require(parent.TextSize)

local dict = {
	anchorPoint = "AnchorPoint",
	automaticSize = "AutomaticSize",
	backgroundColor3 = "BackgroundColor3",
	backgroundTransparency = "BackgroundTransparency",
	layoutOrder = "LayoutOrder",
	position = "Position",
	richText = "RichText",
	size = "Size",
	text = "Text",
	textTruncate = "TextTruncate",
	textWrapped = "TextWrapped",
	textXAlignment = "TextXAlignment",
	textYAlignment = "TextYAlignment",
	zIndex = "ZIndex",
}

local function applyOverrides(p, overrides)
	if overrides == nil then
		return p
	end
	local overrides2 = {}
	for k, override in overrides do
		overrides2[dict[k] or k] = override
	end
	return Cryo.Dictionary.join(p, overrides2)
end

local function SduiTextIconRow(props)
	local layoutOrder = props.layoutOrder
	local anchorPoint = props.anchorPoint
	local automaticSize = props.automaticSize
	local size = props.size
	local zIndex = props.zIndex
	local position = props.position
	local selectable = props.selectable

	local textSizeOffset = TextSize.getTextSizeStore(false).getTextSizeOffset(false)

	local tokens = useTokens()

	local fontStyle = props.fontStyle or tokens.Typography.HeadingSmall
	local textColor = props.textColor or tokens.Color.Content.Emphasis.Color3
	local rounded = math.ceil(fontStyle.LineHeight * fontStyle.FontSize + textSizeOffset)
	local udim
	if props.iconWidth then
		udim = UDim2.new(0, props.iconWidth, 0, props.iconWidth)
	else
		udim = UDim2.new(0, rounded, 0, rounded)
	end
	local iconColor = props.iconColor or textColor

	local active = props.onActivated ~= nil

	local success, text = checkAndFormatPossibleLink(props.text)

	return React.createElement(
		active and "TextButton" or "Frame",
		{
			Position = position,
			AnchorPoint = anchorPoint,
			AutomaticSize = automaticSize,
			Size = size or UDim2.new(1, 0, 0, rounded),
			BackgroundTransparency = props.backgroundStyle and props.backgroundStyle.Transparency or 1,
			BackgroundColor3 = props.backgroundStyle and props.backgroundStyle.Color3 or nil,
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
			ZIndex = zIndex,
			Text = active and "" or nil,
			TextTransparency = if active then 1 else nil,
			AutoButtonColor = if active then false else nil,
			[React.Event.Activated] = if active then props.onActivated else nil,
			Active = active,
			Selectable = selectable,
			[React.Tag] = if props.testId
				then `data-testid={props.testId}`
				else active and "data-testid=--sdui-text-icon-row-button" or "data-testid=--sdui-text-icon-row",
		},
		{
			UICorner = if props.cornerRadius
				then React.createElement("UICorner", { CornerRadius = props.cornerRadius })
				else nil,

			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, props.gap or 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			Text = React.createElement(
				"TextLabel",
				applyOverrides({
					BackgroundTransparency = 1,
					Text = text or "",
					AutomaticSize = Enum.AutomaticSize.X,
					Size = size or UDim2.new(0, 0, 0, rounded),
					FontFace = normalizeFontFace(fontStyle.Font),
					TextSize = fontStyle.FontSize,
					TextTransparency = 0,
					TextColor3 = textColor,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.SplitWord,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = (props.iconFirst and -1 or 1) * 1,
					RichText = if success then true else nil,
					[React.Tag] = "data-testid=--sdui-text-icon-row-text",
				}, props.textOverrides),
				{
					UIFlexItem = if props.textFlexMode
						then React.createElement("UIFlexItem", { FlexMode = props.textFlexMode })
						else nil,
				}
			),

			Icon = if props.icon
				then React.createElement(
					ImageSetLabel,
					applyOverrides({
						LayoutOrder = (props.iconFirst and -1 or 1) * 2,
						Size = udim,
						BackgroundTransparency = 1,
						ImageColor3 = iconColor,
						ImageTransparency = 0,
						Image = props.icon,
						[React.Tag] = "data-testid=--sdui-text-icon-row-icon",
					}, props.iconOverrides)
				)
				else nil,
		}
	)
end

return React.memo(SduiTextIconRow)