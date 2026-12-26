local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local UserList = require(parent.UserList)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId
local userModel = require(parent.UserLib).Models.UserModel

local GameInviteInviteButton = require(script.Parent.GameInviteInviteButton)
local friendMetadataLine = require(script.Parent.friendMetadataLine)

local FFlagGameInviteHidePresenceInOtherExperience = require(GameInvite.Flags.FFlagGameInviteHidePresenceInOtherExperience)
local FFlagGameInviteInExpLivePresence = require(GameInvite.Flags.FFlagGameInviteInExpLivePresence)
local NotificationsCommon = require(parent.NotificationsCommon)
local isInCurrentExperience = require(GameInvite.utils.isInCurrentExperience)

local v = { skipFetch = true }
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local byPresence = {
	[userModel.PresenceType.ONLINE] = "Online",
	[userModel.PresenceType.IN_GAME] = "InGame",
	[userModel.PresenceType.IN_STUDIO] = "InStudio",
	[userModel.PresenceType.OFFLINE] = "Offline",
}

local function GameInviteFriendRow(data)
	local isGameInviteJoinForPioneerEnabled = NotificationsCommon.isGameInviteJoinForPioneerEnabled
	local friend = data.friend
	local id = friend.id
	local rowNumber = data.rowNumber
	local localization = useLocalization({
		inStudio = "Common.Presence.Label.RobloxStudio",
		online = (FFlagGameInviteInExpLivePresence or isGameInviteJoinForPioneerEnabled)
			and "Common.Presence.Label.Online"
			or nil,
	})

	local contextText = friendMetadataLine.getContextText(friend, localization)
	local v2
	if FFlagGameInviteInExpLivePresence or isGameInviteJoinForPioneerEnabled then
		v2 = byPresence[friend.presence]
		local lastLocation = friend.lastLocation
		local getPresenceByUserId = useGetPresenceByUserId(id, v)
		if getPresenceByUserId ~= nil then
			v2 = friendMetadataLine.getLivePresenceType(getPresenceByUserId)
			lastLocation = getPresenceByUserId.lastLocation
		end

		if
			FFlagGameInviteHidePresenceInOtherExperience
			and isGameInviteJoinForPioneerEnabled
			and not isInCurrentExperience(getPresenceByUserId)
		then
			v2 = PresenceType.Offline
			lastLocation = nil
		end
		contextText = friendMetadataLine.getContextTextForPresence(v2, lastLocation, localization)
	end

	local contextualInfo = React.useMemo(function()
		return if contextText ~= nil then { text = contextText } else nil
	end, { contextText })
	local trailingContent = React.useMemo(function()
		return React.createElement(GameInviteInviteButton, {
			userId = id,
			rowNumber = rowNumber,
		})
	end, { id, rowNumber })

	return data.createRow({
		contextualInfo = contextualInfo,
		presence = if FFlagGameInviteInExpLivePresence or isGameInviteJoinForPioneerEnabled
			then v2
			else byPresence[friend.presence],
		trailingContent = trailingContent,
	})
end

return GameInviteFriendRow