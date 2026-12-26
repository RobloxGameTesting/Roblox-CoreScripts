local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent
local Context = FriendsMenu.Context

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local RoactUtils = require(parent.RoactUtils)
local Signals = require(parent.Signals)
local useSignalState = require(parent.SignalsReact).useSignalState

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForGameInvitesStatus = SharedFlags.FFlagUseSignalsForGameInvitesStatus

local getGameInvitesStatusStore =
	if FFlagUseSignalsForGameInvitesStatus then require(parent.NotificationsCommon).GetGameInvitesStatusStore else nil

local LocalizationHelper = require(parent.NotificationsCommon).LocalizationHelper
local Constants = require(FriendsMenu.Constants)
local FriendsListContext = require(Context.FriendsListContext)
local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local useStyle = UIBlox.Core.Style.useStyle
local InviteStatus = Constants.InviteStatus
local getLocalizedStrings = LocalizationHelper.getLocalizedStrings

local v = {
	inviteFriend = "Feature.SettingsHub.Action.InviteFriend",
	[InviteStatus.Success] = "Feature.SettingsHub.Label.Invited",
	[InviteStatus.Moderated] = "Feature.SettingsHub.Label.Moderated",
	[InviteStatus.Pending] = "Feature.SettingsHub.Label.Sending",
}

local function FriendsMenuButton(props)
	local v2

	if FFlagUseSignalsForGameInvitesStatus then
		local id = props.friend and props.friend.id
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				return getGameInvitesStatusStore(false).getGameInvitesStatus(p)[id]
			end)
		end, { id })
		v2 = useSignalState(computed)
	else
		v2 = useSelector(function(p)
			local friend = props.friend
			assert(friend, "friend should be non-nil. Silence type checker.")

			return p.GameInvitesStatus[friend.id]
		end)
	end

	local localizedStrings = getLocalizedStrings(v)

	local friendsList = React.useContext(FriendsListContext)

	local style = useStyle()
	local theme = style and style.Theme
	local font = style and style.Font

	local isFetchingFriends = friendsList.isFetchingFriends
	local textSize = font.BaseSize * font.CaptionHeader.RelativeSize

	local flag = (not v2 or v2 == InviteStatus.Failed) and not props.isFullRowActivatable

	if flag then
		return React.createElement(Button, {
			buttonType = ButtonType.Secondary,
			isDisabled = isFetchingFriends,
			isLoading = false,
			onActivated = props.onInvite,
			standardSize = StandardButtonSize.XSmall,
			fitContent = true,
			anchorPoint = props.anchorPoint,
			position = props.position,
			text = localizedStrings.inviteFriend,
			layoutOrder = props.layoutOrder,
		})
	end
	local inviteFriend = localizedStrings[v2] or localizedStrings.inviteFriend

	return React.createElement("TextLabel", {
		BackgroundTransparency = 1,
		Text = inviteFriend,
		TextSize = textSize,
		TextWrapped = true,
		Size = props.size,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		TextColor3 = theme.TextDefault.Color,
		FontFace = normalizeFontFace(style.Tokens.Typography.CaptionLarge.Font),
		LayoutOrder = props.layoutOrder,
	})
end

return FriendsMenuButton