local LocalizationService = game:GetService("LocalizationService")

local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local NumberLocalization = require(parent.Localization).NumberLocalization
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images

local function PriceIcon(props)
	return React.createElement(ImageSetLabel, {
		Size = props.Size,
		Image = Images["icons/common/robux_small"],
		ImageColor3 = props.color,
		ImageTransparency = 0,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
	})
end

local function Price_DEPRECATED(props)
	local designTokens = useDesignTokens()

	return React.createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		},
		React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, designTokens.Size.Size_100),
		}),
		React.createElement(PriceIcon, {
			Size = UDim2.fromOffset(props.fontStyle.FontSize, props.fontStyle.FontSize),
			color = props.colorStyle.Color3,
			LayoutOrder = 1,
		}),
		React.createElement(StyledTextLabel, {
			fontStyle = props.fontStyle,
			colorStyle = props.colorStyle,
			text = NumberLocalization.localize(props.amount, LocalizationService.RobloxLocaleId),
			textXAlignment = Enum.TextXAlignment.Right,
			layoutOrder = 2,
		})
	)
end

return Price_DEPRECATED