local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local LocalizationHelper = require(parent.NotificationsCommon).LocalizationHelper

local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local getLocalizedStrings = LocalizationHelper.getLocalizedStrings

local iconsmenufriends_large = Images["icons/menu/friends_large"]

local function EmptyFriendsList()
	local style = useStyle()
	local theme = style.Theme
	local font = style.Font

	local v = { noFriendsText = "Feature.SettingsHub.Label.NoFriendsPageMessage" }
	local localizedStrings = getLocalizedStrings(v)

	local textSize = font.BaseSize * font.Body.RelativeSize

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, -20),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Name = "EmptyFriendsList",
	}, {
		listLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),
		friendsIcon = React.createElement(ImageSetLabel, {
			Image = iconsmenufriends_large,
			Size = UDim2.new(0, 48, 0, 48),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}),
		subtitle = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = localizedStrings.noFriendsText,
			TextColor3 = theme.TextDefault.Color,
			TextTransparency = theme.TextDefault.Transparency,
			TextSize = textSize,
			TextWrapped = true,
			FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, textSize),
			TextYAlignment = Enum.TextYAlignment.Top,
		}),
	})
end

return EmptyFriendsList