local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Images = UIBlox.App.ImageSet.Images
local useCursor = UIBlox.App.SelectionCursor.useCursor
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local useTokens = Foundation.Hooks.useTokens
local FFlagSduiComponentsUseFoundationTokens = require(parent.SharedFlags).FFlagSduiComponentsUseFoundationTokens

local iconsnavigationpushRight = Images["icons/navigation/pushRight"]

function SeeAllTile(props)
	local size = props.size
	local layoutOrder = props.layoutOrder

	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()
	local localization = useLocalization({ seeAll = "Feature.Home.ActionSeeAll" })
	local udim = UDim.new(0, tokens.Size.Size_200)

	local selectionImageObject = useCursor(udim)

	local titleLarge = tokens.Typography.TitleLarge
	local color3 = tokens.Color.Content.Emphasis.Color3
	local emphasisColor3 = tokens.Color.Content.Emphasis.Color3
	local transparency = tokens.Color.Content.Emphasis.Transparency

	local title = props.title or localization.seeAll
	local icon = props.icon or iconsnavigationpushRight
	local size_900 = tokens.Size.Size_900

	return React.createElement("TextButton", {
		AutoButtonColor = false,
		Text = "",
		Size = size,
		LayoutOrder = layoutOrder,
		BackgroundTransparency = tokens.Color.Surface.Surface_300.Transparency,
		BackgroundColor3 = tokens.Color.Surface.Surface_300.Color3,
		[React.Event.Activated] = props.onActivated,
		SelectionImageObject = selectionImageObject,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = udim }),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Size.Size_100),
		}),
		Icon = React.createElement(ImageSetLabel, {
			Size = UDim2.fromOffset(size_900, size_900),
			BackgroundTransparency = 1,
			Image = icon,
			ImageColor3 = emphasisColor3,
			ImageTransparency = transparency,
			LayoutOrder = 1,
		}),
		Title = React.createElement("TextLabel", {
			Text = title,
			Size = UDim2.new(1, 0, 0, titleLarge.FontSize),
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
			FontFace = normalizeFontFace(titleLarge.Font),
			TextSize = titleLarge.FontSize,
			TextColor3 = color3,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
		}),
	})
end

return SeeAllTile