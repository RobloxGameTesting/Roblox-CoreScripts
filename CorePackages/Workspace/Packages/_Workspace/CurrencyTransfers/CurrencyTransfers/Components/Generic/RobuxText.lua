local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local formatNumber = require(CurrencyTransfers.Utils.formatNumber)

local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local View = Foundation.View
local Text = Foundation.Text
local getIconRichText = Foundation.Utility.getIconRichText
local useTokens = Foundation.Hooks.useTokens

local GetFFlagCurrencyTransferCenterRobuxIcon = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferCenterRobuxIcon)

local function RobuxText(props)
	local text = React.useMemo(function()
		return formatNumber(LocalizationService.RobloxLocaleId, props.amount or 0)
	end, { props.amount, LocalizationService.RobloxLocaleId })

	if GetFFlagCurrencyTransferCenterRobuxIcon() then
		local tokens = useTokens()
		local fontSize = tokens.Typography.HeadingLarge.FontSize
		local xOffset = math.round(fontSize)
		local fontSize2 = math.round(tokens.Typography.DisplaySmall.FontSize)

		return (React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, fontSize2),
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			IconWrapper = React.createElement("Frame", {
				Size = UDim2.fromOffset(xOffset, fontSize2),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				RobuxIcon = React.createElement(Icon, {
					name = "robux",
					size = fontSize,
					style = tokens.Color.Content.Emphasis,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 4),
				}),
			}),
			RobuxAmount = React.createElement(Text, {
				Text = text,
				fontStyle = tokens.Typography.DisplaySmall,
				textStyle = tokens.Color.Content.Emphasis,
				Size = UDim2.fromOffset(0, fontSize2),
				AutomaticSize = Enum.AutomaticSize.X,
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 2,
			}),
		}))
	end

	return React.createElement(View, {
		tag = "row align-x-center align-y-center auto-xy",
		LayoutOrder = props.layoutOrder,
	}, {
		RobuxIcon = React.createElement(Text, {
			Text = getIconRichText("robux"),
			tag = "auto-xy text-heading-large content-emphasis text-align-x-center",
			RichText = true,
			LayoutOrder = 1,
		}),
		Spacer = React.createElement(View, {
			tag = "auto-xy",
			Size = UDim2.new(0, 4, 0, 0),
			LayoutOrder = 2,
		}),
		RobuxAmount = React.createElement(Text, {
			Text = text,
			tag = "auto-xy text-display-small content-emphasis text-align-x-center",
			LayoutOrder = 3,
		}),
	})
end

return RobuxText