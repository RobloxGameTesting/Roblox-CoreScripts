local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local userModel = require(parent.UserLib).Models.UserModel
local LocalizationHelper = require(parent.NotificationsCommon).LocalizationHelper
local NotificationsCommon = require(parent.NotificationsCommon)
local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local useStyle = UIBlox.Core.Style.useStyle
local getLocalizedStrings = LocalizationHelper.getLocalizedStrings

local GetFFlagLuaAppEnableOpenTypeSupport = require(parent.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local useIsRobloxSubscriber = require(parent.UserProfiles).Hooks.useIsRobloxSubscriber

local options = {
	online = "Common.Presence.Label.Online",
	inStudio = "Common.Presence.Label.RobloxStudio",
}
local iconslogostudiologo_small = Images["icons/logo/studiologo_small"]

local function fn(friend, localizedStrings) -- 1 equivalent call inferred from this helper
	if friend.presence == userModel.PresenceType.IN_GAME then
		return friend.lastLocation
	elseif friend.presence == userModel.PresenceType.ONLINE then
		return localizedStrings.online
	elseif friend.presence == userModel.PresenceType.IN_STUDIO then
		return localizedStrings.inStudio
	end
	return "@" .. friend.name
end

local function FriendInfo(props)
	local style = useStyle()

	local theme = style.Theme
	local font = style.Font

	local textSize = font.BaseSize * font.Header2.RelativeSize
	local textSize2 = font.BaseSize * font.CaptionBody.RelativeSize

	local localizedStrings = getLocalizedStrings(options)

	local friend = props.friend
	assert(friend, "friend should be non-nil. Silence type checker.")
	local flag = friend.presence == userModel.PresenceType.IN_STUDIO

	local isRobloxSubscriber = useIsRobloxSubscriber(if FFlagEnableBlackbirdCheck and friend.id then friend.id else nil)

	local displayName
	if props.isFetchingFriendsNames then
		displayName = React.createElement(Skeleton, {
			Size = UDim2.new(0, 120, 0, 10),
			radius = Radius.Small,
			LayoutOrder = 1,
		})
	elseif FFlagEnableBlackbirdCheck and isRobloxSubscriber then
		displayName = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, textSize),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			DisplayName = React.createElement("TextLabel", {
				Size = UDim2.new(0, 0, 0, textSize),
				AutomaticSize = Enum.AutomaticSize.XY,
				Text = friend.displayName,
				TextSize = textSize,
				TextColor3 = theme.TextEmphasis.Color,
				TextTransparency = theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 1,
			}, {
				UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink }),
			}),
			SubscriptionBadge = React.createElement(Foundation.Icon, {
				name = Foundation.Enums.IconName.RobloxPlus,
				size = Foundation.Enums.IconSize.Small,
				style = {
					Color3 = theme.TextEmphasis.Color,
					Transparency = theme.TextEmphasis.Transparency,
				},
				LayoutOrder = 2,
			}),
		})
	else
		displayName = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, textSize),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = friend.displayName,
			TextSize = textSize,
			TextColor3 = theme.TextEmphasis.Color,
			TextTransparency = theme.TextEmphasis.Transparency,
			FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 1,
		})
	end

	return React.createElement("Frame", {
		Position = props.position,
		Size = props.size,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink }),
		Padding = React.createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) }),
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 4),
		}),
		DisplayName = displayName,
		UserContextContainer = props.isFetchingFriendsNames and React.createElement(Skeleton, {
			Size = UDim2.new(0, 80, 0, 10),
			radius = Radius.Small,
			LayoutOrder = 2,
		}) or React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, textSize2),
			ClipsDescendants = true,
		}, {
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
			}),
			StudioImage = flag and React.createElement(ImageSetLabel, {
				Image = iconslogostudiologo_small,
				ImageColor3 = theme.TextDefault.Color,
				ImageTransparency = theme.TextDefault.Transparency,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, textSize2, 0, textSize2),
				LayoutOrder = 1,
			}),
			UserContext = React.createElement("TextLabel", {
				Size = UDim2.new(1, -textSize2, 0, textSize2),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = fn(friend, localizedStrings), -- inferred equivalent call
				TextSize = textSize2,
				TextColor3 = theme.TextEmphasis.Color,
				TextTransparency = theme.TextEmphasis.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodySmall.Font),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 2,
				OpenTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport()
					then OpenTypeSupport:getUserNameStylisticAlternative()
					else nil,
			}),
		}),
	})
end

return FriendInfo