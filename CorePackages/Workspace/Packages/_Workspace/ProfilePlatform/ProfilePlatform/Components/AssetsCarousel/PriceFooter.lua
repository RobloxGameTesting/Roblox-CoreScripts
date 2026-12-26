local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle
local Images = UIBlox.App.ImageSet.Images

local Localization = require(parent.Localization)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local useLocalization = Localization.Hooks.useLocalization

local FFlagProfilePlatformFixResaleLimitedPrice = require(ProfilePlatform.Flags.FFlagProfilePlatformFixResaleLimitedPrice)

local iconscommonrobux = Images["icons/common/robux"]

local function PriceFooter(props)
	local style = useStyle()
	local font = style.Font
	local theme = style.Theme
	local textSize = font.BaseSize * font.SubHeader1.RelativeSize
	local vector2 = Vector2.new(textSize, textSize)

	local localization = useLocalization({
		freeText = TextKeys.CatalogLabelFree,
		offSaleText = TextKeys.CatalogLabelOffSale,
	})

	local text
	local flag = false

	if props.isOffSale then
		if FFlagProfilePlatformFixResaleLimitedPrice and props.lowestResalePrice and props.lowestResalePrice > 0 then
			text = tostring(props.lowestResalePrice)
			flag = true
		else
			text = localization.offSaleText
		end
	elseif props.price == 0 then
		text = localization.freeText
	elseif props.price then
		text = tostring(props.price)
		flag = true
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.fromOffset(0, -4),
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 4),
		}),

		Icon = if flag
			then React.createElement(ImageSetLabel, {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Image = iconscommonrobux,
				ImageColor3 = theme.IconEmphasis.Color,
				ImageTransparency = theme.IconEmphasis.Transparency,
				Size = UDim2.fromOffset(vector2.X, vector2.Y),
			})
			else nil,

		Text = React.createElement("TextLabel", {
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, if flag then -(vector2.X + 4) else 0, 1, 0),
			FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
			TextColor3 = theme.SecondaryContent.Color,
			TextTransparency = theme.SecondaryContent.Transparency,
			TextSize = textSize,
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
	})
end

return PriceFooter