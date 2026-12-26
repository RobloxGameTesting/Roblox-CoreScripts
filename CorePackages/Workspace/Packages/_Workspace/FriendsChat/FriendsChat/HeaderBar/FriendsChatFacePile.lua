local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local escapeRichText = require(parent.ChatUIPrimitives).Utils.escapeRichText

local getFacePileParticipantIds = require(script.Parent.getFacePileParticipantIds)
local useFacePilePresence = require(script.Parent.useFacePilePresence)

local function FriendsChatFacePile(props)
	local hasParticipantUserIds = props.participantUserIds ~= nil and #props.participantUserIds > 0
	local facePileParticipantIds = getFacePileParticipantIds(props.participantUserIds or {}, props.localUserId)
	local userPresenceType = useFacePilePresence(facePileParticipantIds)

	if not hasParticipantUserIds then
		return nil
	end

	return React.createElement(UserTile, {
		userId = tostring(facePileParticipantIds[1]),
		facePileSecondUserId = if facePileParticipantIds[2] then tostring(facePileParticipantIds[2]) else nil,
		layoutMode = LayoutMode.wide,
		title = if props.titleText then escapeRichText(props.titleText) else props.titleText,
		titleStyle = props.titleStyle,
		userPresenceType = userPresenceType,
		onActivated = props.onActivated,
		selectable = props.selectable,
		customTextTruncation = Enum.TextTruncate.SplitWord,
	})
end

return FriendsChatFacePile