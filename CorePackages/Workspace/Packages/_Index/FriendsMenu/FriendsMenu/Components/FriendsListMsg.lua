local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local LocalizationHelper = require(parent.NotificationsCommon).LocalizationHelper

local useStyle = UIBlox.Core.Style.useStyle
local getLocalizedStrings = LocalizationHelper.getLocalizedStrings

local function FriendsListMsg(p)
	local style = useStyle()
	local theme = style.Theme
	local font = style.Font

	local options = {
		errorFriendsList = "Feature.SettingsHub.Label.FriendsListLoadErrorMessage",
		noResultFriendsList = "Feature.SettingsHub.Label.InviteSearchNoResults",
	}

	local textSize = font.BaseSize * font.Body.RelativeSize
	local localizedStrings = getLocalizedStrings(options)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Name = p.msgType,
	}, {
		subtitle = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = localizedStrings[p.msgType],
			TextColor3 = theme.TextDefault.Color,
			TextTransparency = theme.TextDefault.Transparency,
			TextSize = textSize,
			TextWrapped = true,
			FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
			Size = UDim2.new(1, 0, 0, textSize),
			Position = UDim2.new(0, 0, 0.4, 0),
			TextYAlignment = Enum.TextYAlignment.Top,
		}),
	})
end

return FriendsListMsg