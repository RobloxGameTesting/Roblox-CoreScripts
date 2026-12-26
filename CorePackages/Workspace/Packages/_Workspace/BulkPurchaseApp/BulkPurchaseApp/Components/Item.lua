local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useDesignTokens = require(parent.Style).useDesignTokens

local SharedFlags = require(parent.SharedFlags)

local FFlagReplaceMissingDesignTokens = SharedFlags.FFlagReplaceMissingDesignTokens

local Box = require(script.Parent.Box)

local function mapTokens(data)
	local size_1200 = data.Size.Size_1200
	local size_200 = data.Size.Size_200

	return {
		fontStyle = data.Typography.BodyLarge,
		colorStyle = data.Color.Content.Default,
		imageRightMargin = data.Size.Size_300,
		imageBoxSize = size_1200,
		imageBoxPadding = size_200,
		imageBoxTransparency = data.Color.Common.Shimmer.Transparency,
		imageBoxBackgroundColor = data.Color.Common.Shimmer.Color3,
		imageBoxCornerRadius = data.Radius.Medium,
		imageSize = size_1200 - size_200 * 2,
	}
end

local function Item(props)
	local designTokens = useDesignTokens(mapTokens)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, designTokens.imageBoxSize),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, {
		ImageBox = React.createElement(Box, {
			Size = UDim2.fromOffset(designTokens.imageBoxSize, designTokens.imageBoxSize),
			BorderSizePixel = 0,
			BackgroundTransparency = designTokens.imageBoxTransparency,
			BackgroundColor3 = designTokens.imageBoxBackgroundColor,
			padding = {
				designTokens.imageBoxPadding,
				designTokens.imageBoxPadding,
				designTokens.imageBoxPadding,
				designTokens.imageBoxPadding,
			},
			cornerRadius = UDim.new(0, designTokens.imageBoxCornerRadius),
		}, {
			Image = React.createElement("ImageLabel", {
				Image = props.image,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(designTokens.imageSize, designTokens.imageSize),
				[React.Tag] = "data-testid=BulkPurchaseApp_ItemImage",
			}),
		}),
		LineItem = React.createElement(
			"Frame",
			{
				Position = UDim2.fromOffset(designTokens.imageBoxSize + designTokens.imageRightMargin, 0),
				Size = UDim2.new(1, -(designTokens.imageBoxSize + designTokens.imageRightMargin), 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			},
			React.createElement(StyledTextLabel, {
				fontStyle = designTokens.fontStyle,
				colorStyle = designTokens.colorStyle,
				text = props.name,
				textTruncate = Enum.TextTruncate.AtEnd,
				textYAlignment = Enum.TextYAlignment.Top,
				size = UDim2.new(0.66, 0, 1, 0),
				lineHeight = if FFlagReplaceMissingDesignTokens
					then designTokens.fontStyle.LineHeight
					else designTokens.fontStyle.lineHeight,
			}),
			React.createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0.33, 0, 1, 0),
				Position = UDim2.new(1, 0, 0, 0),
			}, props.endSlot)
		),
	})
end

return Item