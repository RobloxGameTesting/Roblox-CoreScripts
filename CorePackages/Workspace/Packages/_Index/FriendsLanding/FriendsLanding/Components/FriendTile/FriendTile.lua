local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local dependencies = require(FriendsLanding.dependencies)
local React = dependencies.React

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local t = dependencies.t
local withStyle = UIBlox.Style.withStyle
local withLocalization = dependencies.withLocalization
local UserProfiles = require(parent.UserProfiles)
local userPresenceText = require(FriendsLanding.Friends.userPresenceText)
local userPresenceIcon = require(FriendsLanding.Friends.userPresenceIcon)
local getCorrectUserPresence = require(FriendsLanding.Friends.getCorrectUserPresence)

local memoize = dependencies.memoize
local createRelevancyInfo = require(script.Parent.createRelevancyInfo)

local SocialCommon = require(parent.SocialCommon)
local UserList = require(parent.UserList)
local ButtonTypes = UserList.Enums.ButtonTypes

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local FriendTileWithTrustedIndicator = require(script.Parent.FriendTileWithTrustedIndicator)

local FFlagFriendsPageUserListEnabled = require(parent.SharedFlags).FFlagFriendsPageUserListEnabled
local FFlagFriendsPageViewBtnEnabled = require(parent.SharedFlags).FFlagFriendsPageViewBtnEnabled
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagFriendsPageUserListCtaEnabled = require(FriendsLanding.Flags.FFlagFriendsPageUserListCtaEnabled)

local FriendTile = Roact.PureComponent:extend("FriendTile")

FriendTile.validateProps = t.strictInterface({
	user = t.table,
	index = t.number,
	openPlayerProfileHandle = t.callback,
	pageLoadingTimeReport = t.optional(t.callback),
	createRow = t.optional(t.callback),

	selected = t.optional(t.boolean),
	focusGuiObject = t.optional(t.callback),

	userProfile = t.optional(t.table),
	trustedConnection = t.optional(t.boolean),
	isRobloxSubscriber = t.optional(t.boolean),

	isLuobu = t.optional(t.boolean),
	buttons = t.optional(t.array(t.strictInterface({
		icon = t.optional(t.string),
		onActivated = t.optional(t.callback),
		isSecondary = t.optional(t.boolean),
		isDisabled = t.optional(t.boolean),
	}))),
})

FriendTile.defaultProps = {
	user = { username = "" },
	openPlayerProfileHandle = function() end,
	isLuobu = false,
	index = 1,
	buttons = nil,
	trustedConnection = false,
}

function FriendTile:init()
	self.state = { isFirstRender = true }
	self.makeRelevancyInfo = memoize(createRelevancyInfo)
	self.playerTileRef = Roact.createRef()

	function self.checkAndSetSelected()
		if self.props.selected and self.props.focusGuiObject then
			local value = self.playerTileRef:getValue()
			if value then
				self.props.focusGuiObject(value)
			end
		end
	end

	if FFlagFriendsPageUserListEnabled then
		self.getPresenceType = function(value)
			local text = tostring(value or "")
			return string.gsub(text, "PresenceType%.", "") or SocialCommon.Enums.PresenceTypes.Offline
		end
	else
		self.getPresenceType = nil
	end

	function self.openProfilePeekViewHandle()
		return self.props.openPlayerProfileHandle(self.props.user.id, self.props.index, self.props.user)
	end
end

function FriendTile:didMount()
	if self.props.pageLoadingTimeReport then
		self.props.pageLoadingTimeReport()
	end

	self.checkAndSetSelected()
end

function FriendTile:render()
	local user = self.props.user
	local correctUserPresence = getCorrectUserPresence(user)

	local presenceText = userPresenceText[correctUserPresence]
	local entry = userPresenceIcon[correctUserPresence]

	local value = self.playerTileRef:getValue()
	if not value then
		self:setState({ isFirstRender = false })
	end
	return withStyle(function(p)
		return withLocalization({
			presenceText = presenceText,
			accountDeletedText = "Feature.Friends.Action.AccountDeleted",
			trustedText = "Feature.Friends.TrustedConnection.Label.Trusted",
		})(function(p2)
			local presenceText = p2.presenceText or nil
			local accountDeletedText = p2.accountDeletedText

			if FFlagFriendsPageUserListEnabled then
				local relevancyInfo = self.makeRelevancyInfo(
					user,
					presenceText,
					entry,
					nil,
					p.Theme,
					self.props.index,
					self.props.isLuobu,
					p.Font,
					accountDeletedText,
					true
				)

				return self.props.createRow({
					onRowActivated = self.openProfilePeekViewHandle,
					contextualInfo = relevancyInfo and {
						text = relevancyInfo.text,
						icon = relevancyInfo.icon,
					},
					presence = self.getPresenceType(correctUserPresence),
					primaryCta = if FFlagFriendsPageUserListCtaEnabled then nil
						elseif FFlagFriendsPageViewBtnEnabled then {
							type = ButtonTypes.View,
							onActivated = self.openProfilePeekViewHandle,
							variant = ButtonVariant.Standard,
							minWidth = 64,
							maxWidth = 90,
						}
						else nil,
				})
			end

			local combinedName
			local formattedUsername
			if self.props.userProfile then
				combinedName = self.props.userProfile.names.combinedName
				formattedUsername = UserProfiles.Formatters.formatUsername(self.props.userProfile.names.username)
				user.isDeleted = self.props.userProfile.isDeleted
			end
			local title = combinedName or user.displayName
			local subtitle = formattedUsername or "@" .. user.username

			local relevancyInfo
			if combinedName then
				relevancyInfo = self.makeRelevancyInfo(
					user,
					presenceText,
					entry,
					nil,
					p.Theme,
					self.props.index,
					self.props.isLuobu,
					p.Font,
					accountDeletedText,
					true
				)
			end
			local isVerified = self.props.userProfile and self.props.userProfile.isVerified
			return React.createElement(FriendTileWithTrustedIndicator, {
				user = user,
				userPresence = correctUserPresence,
				title = title,
				subtitle = subtitle,
				relevancyInfo = relevancyInfo,
				index = self.props.index,
				openPlayerProfile = self.openProfilePeekViewHandle,
				playerTileRef = self.playerTileRef,
				buttons = self.props.buttons,
				isTrustedConnection = self.props.trustedConnection,
				isVerified = isVerified,
				isRobloxSubscriber = if FFlagEnableBlackbirdCheck then self.props.isRobloxSubscriber else nil,
			})
		end)
	end)
end

return FriendTile