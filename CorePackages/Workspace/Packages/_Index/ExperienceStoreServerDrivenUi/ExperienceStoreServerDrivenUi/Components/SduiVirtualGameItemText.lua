local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local TextSize = require(parent.TextSize)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Tooltip = Foundation.Tooltip
local useTokens = Foundation.Hooks.useTokens

local IconName = Foundation.Enums.IconName
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local v = { pendingReceiptTooltip = "Purchasing.PurchaseDialog.Message.PendingDeveloperProductOnHome" }

local function resolveTag(value: string?, tag: string): string? -- 13 equivalent calls inferred from this helper
	if typeof(value) == "string" and value ~= "" then
		return value
	end
	return tag
end

local function resolveIconStyle(priceRobuxIconStyle, p) -- 2 equivalent calls inferred from this helper
	if priceRobuxIconStyle ~= nil then
		return priceRobuxIconStyle
	end
	return p
end

local function SduiVirtualGameItemText(props)
	local tokens = useTokens()
	local localization = useLocalization(v)
	local pendingReceiptsCountText = props.pendingReceiptsCountText
	local flag = typeof(pendingReceiptsCountText) == "string" and pendingReceiptsCountText ~= ""
	local text = if flag then pendingReceiptsCountText else nil
	local pendingReceiptsTooltipText = props.pendingReceiptsTooltipText

	local text2
	if flag then
		text2 = if typeof(pendingReceiptsTooltipText) == "string" and pendingReceiptsTooltipText ~= ""
			then pendingReceiptsTooltipText
			else localization.pendingReceiptTooltip
	end

	local flag2 = typeof(props.title) == "string" and props.title ~= ""
	local titleMaxLines
	if props.titleMaxLines ~= nil and props.titleMaxLines > 0 then
		titleMaxLines = props.titleMaxLines
	else
		titleMaxLines = 2
	end

	local fontStyle = if props.titleFontStyle ~= nil then props.titleFontStyle else tokens.Typography.TitleMedium
	local textSizeOffset = TextSize.getTextSizeStore(false).getTextSizeOffset(false)

	local yOffset
	if flag2 then
		yOffset = math.ceil(titleMaxLines * (fontStyle.LineHeight * fontStyle.FontSize + textSizeOffset))
	else
		yOffset = 0
	end

	local flag3 = typeof(props.priceText) == "string" and props.priceText ~= ""

	local v2 = flag3 and props.showBasePriceCrossed == true and props.basePriceText ~= nil and props.basePriceText ~= ""
	local hideRobuxIconInPrice = props.hideRobuxIconInPrice == true

	local priceRobuxIconSize
	if props.priceRobuxIconSize ~= nil then
		priceRobuxIconSize = props.priceRobuxIconSize
	else
		priceRobuxIconSize = "Small"
	end

	local iconStyle = resolveIconStyle(props.priceRobuxIconStyle, tokens.Color.Content.Emphasis) -- inferred equivalent call
	local basePriceRobuxIconSize
	if props.basePriceRobuxIconSize ~= nil then
		basePriceRobuxIconSize = props.basePriceRobuxIconSize
	else
		basePriceRobuxIconSize = "XSmall"
	end

	local iconStyle2 = resolveIconStyle(props.basePriceRobuxIconStyle, tokens.Color.Content.Muted) -- inferred equivalent call
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = resolveTag(props.tag, "col fill auto-xy"), -- inferred equivalent call
		testId = props.testId,
	}, {
		Title = if flag2
			then React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.title,
				TextWrapped = true,

				TextTruncate = Enum.TextTruncate.AtEnd,
				fontStyle = fontStyle,
				Size = UDim2.new(1, 0, 0, yOffset),
				tag = resolveTag( -- inferred equivalent call
					props.titleTag,
					"size-full-0 text-wrap text-align-x-left text-truncate-end content-emphasis"
				),
				testId = if props.testId then `{props.testId}--title` else nil,
			})
			else nil,

		PriceRow = if flag3 or flag
			then React.createElement(View, {
				LayoutOrder = 2,

				tag = resolveTag(props.priceRowTag, "row align-y-center gap-small auto-xy"), -- inferred equivalent call
				testId = if props.testId then `{props.testId}--price-row` else nil,
			}, {
				CurrentPrice = if flag3
					then React.createElement(View, {
						LayoutOrder = 1,
						tag = resolveTag(props.currentPriceTag, "row align-y-center gap-xsmall auto-xy"), -- inferred equivalent call
						testId = if props.testId then `{props.testId}--current-price` else nil,
					}, {
						RobuxIcon = if not hideRobuxIconInPrice
							then React.createElement(Icon, {
								name = IconName.Robux,
								size = priceRobuxIconSize,
								style = iconStyle,
								LayoutOrder = 1,
								testId = if props.testId then `{props.testId}--price-robux-icon` else nil,
							})
							else nil,

						Price = React.createElement(Text, {
							LayoutOrder = 2,
							Text = props.priceText,
							tag = resolveTag( -- inferred equivalent call
								props.priceTextTag,
								"auto-xy text-align-x-left text-body-medium content-emphasis"
							),
						}),
					})
					else nil,

				BasePrice = if v2
					then React.createElement(View, {
						LayoutOrder = 2,
						tag = resolveTag(props.basePriceTag, "auto-xy"), -- inferred equivalent call
						testId = if props.testId then `{props.testId}--base-price` else nil,
					}, {
						Content = React.createElement(
							View,
							{
								tag = resolveTag(props.basePriceContentTag, "row align-y-center gap-xsmall auto-xy"), -- inferred equivalent call
							},
							{
								RobuxIcon = React.createElement(Icon, {
									name = IconName.Robux,
									size = basePriceRobuxIconSize,
									style = iconStyle2,
									LayoutOrder = 1,
									testId = if props.testId then `{props.testId}--base-price-robux-icon` else nil,
								}),
								Price = React.createElement(Text, {
									LayoutOrder = 2,
									Text = props.basePriceText,
									tag = resolveTag( -- inferred equivalent call
										props.basePriceTextTag,
										"auto-xy text-align-x-left text-body-small content-muted"
									),
								}),
							}
						),

						Strikethrough = React.createElement(View, {
							tag = resolveTag( -- inferred equivalent call
								props.strikethroughTag,
								"bg-system-neutral position-center-center anchor-center-center"
							),
							Size = UDim2.new(1, 0, 0, 1),
							ZIndex = 2,
							testId = if props.testId then `{props.testId}--base-price-strikethrough` else nil,
						}),
					})
					else nil,

				OwnedCount = if flag
					then React.createElement(View, {
						LayoutOrder = 3,

						tag = resolveTag(props.ownedCountTag, "row align-y-center gap-xsmall auto-xy"), -- inferred equivalent call
						testId = if props.testId then `{props.testId}--owned-count` else nil,
					}, {
						Dot = if flag3
							then React.createElement(Text, {
								LayoutOrder = 1,
								Text = resolveTag(props.ownedCountSeparatorText, "·"), -- inferred equivalent call
								tag = resolveTag( -- inferred equivalent call
									props.ownedCountSeparatorTag,
									"auto-xy text-body-medium content-default"
								),
								testId = if props.testId then `{props.testId}--owned-count-separator` else nil,
							})
							else nil,

						Label = React.createElement(
							Tooltip,
							{
								LayoutOrder = 2,
								title = "",
								text = text2,
								side = PopoverSide.Top,
								align = PopoverAlign.Center,
							},
							React.createElement(View, {
								tag = "auto-xy",

								onStateChanged = function(_) end,
								testId = if props.testId then `{props.testId}--owned-count-tooltip` else nil,
							}, {
								Text = React.createElement(Text, {
									Text = text,
									tag = resolveTag(props.ownedCountTextTag, "auto-xy text-body-medium content-muted"), -- inferred equivalent call
									testId = if props.testId then `{props.testId}--owned-count-label` else nil,
								}),
							})
						),
					})
					else nil,
			})
			else nil,
	})
end

return React.memo(SduiVirtualGameItemText)